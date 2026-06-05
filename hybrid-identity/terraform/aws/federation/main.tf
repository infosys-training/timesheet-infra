###############################################################################
# AWS IAM – SAML/OIDC Federation with On-Prem IdP
#
# Configures AWS IAM as a relying party for an on-prem SAML/OIDC IdP:
#   - SAML Identity Provider
#   - OIDC Identity Provider
#   - IAM Roles for federated access (with condition keys)
#   - STS assume-role policies scoped by SAML attributes
#
# Pattern: FEDERATION – On-prem IdP issues tokens; AWS trusts them via STS
###############################################################################

terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.30"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

###############################################################################
# SAML Identity Provider
###############################################################################

resource "aws_iam_saml_provider" "onprem" {
  name                   = "${var.prefix}-onprem-saml-idp"
  saml_metadata_document = var.saml_metadata_document

  tags = var.tags
}

###############################################################################
# OIDC Identity Provider (alternative or complement to SAML)
###############################################################################

resource "aws_iam_openid_connect_provider" "onprem" {
  count = var.enable_oidc ? 1 : 0

  url             = var.oidc_provider_url
  client_id_list  = var.oidc_client_ids
  thumbprint_list = var.oidc_thumbprints

  tags = merge(var.tags, {
    Name = "${var.prefix}-onprem-oidc-idp"
  })
}

###############################################################################
# IAM Roles for Federated Users
###############################################################################

# Admin role – for users in the on-prem "AWS-Admins" AD group
resource "aws_iam_role" "federated_admin" {
  name                 = "${var.prefix}-federated-admin"
  max_session_duration = var.max_session_duration

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_saml_provider.onprem.arn
        }
        Action = "sts:AssumeRoleWithSAML"
        Condition = {
          StringEquals = {
            "SAML:aud" = "https://signin.aws.amazon.com/saml"
          }
          StringLike = {
            "SAML:sub" = var.admin_saml_subjects
          }
        }
      }
    ]
  })

  tags = merge(var.tags, {
    FederationRole = "admin"
  })
}

resource "aws_iam_role_policy_attachment" "federated_admin" {
  role       = aws_iam_role.federated_admin.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AdministratorAccess"
}

# Read-only role – for users in "AWS-ReadOnly" AD group
resource "aws_iam_role" "federated_readonly" {
  name                 = "${var.prefix}-federated-readonly"
  max_session_duration = var.max_session_duration

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_saml_provider.onprem.arn
        }
        Action = "sts:AssumeRoleWithSAML"
        Condition = {
          StringEquals = {
            "SAML:aud" = "https://signin.aws.amazon.com/saml"
          }
        }
      }
    ]
  })

  tags = merge(var.tags, {
    FederationRole = "readonly"
  })
}

resource "aws_iam_role_policy_attachment" "federated_readonly" {
  role       = aws_iam_role.federated_readonly.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/ReadOnlyAccess"
}

# Developer role – scoped to specific services
resource "aws_iam_role" "federated_developer" {
  name                 = "${var.prefix}-federated-developer"
  max_session_duration = var.max_session_duration

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_saml_provider.onprem.arn
        }
        Action = "sts:AssumeRoleWithSAML"
        Condition = {
          StringEquals = {
            "SAML:aud" = "https://signin.aws.amazon.com/saml"
          }
          StringLike = {
            "SAML:sub" = var.developer_saml_subjects
          }
        }
      }
    ]
  })

  tags = merge(var.tags, {
    FederationRole = "developer"
  })
}

resource "aws_iam_policy" "developer" {
  name        = "${var.prefix}-federated-developer-policy"
  description = "Scoped policy for federated developers"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowComputeAndStorage"
        Effect = "Allow"
        Action = [
          "ec2:Describe*",
          "ec2:RunInstances",
          "ec2:StartInstances",
          "ec2:StopInstances",
          "s3:*",
          "lambda:*",
          "logs:*",
          "cloudwatch:*",
          "ecr:*",
          "ecs:*",
          "rds:Describe*",
          "dynamodb:*",
          "sqs:*",
          "sns:*",
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:RequestedRegion" = var.allowed_regions
          }
        }
      },
      {
        Sid    = "DenyIAMEscalation"
        Effect = "Deny"
        Action = [
          "iam:CreateUser",
          "iam:CreateRole",
          "iam:AttachRolePolicy",
          "iam:PutRolePolicy",
          "organizations:*",
        ]
        Resource = "*"
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "federated_developer" {
  role       = aws_iam_role.federated_developer.name
  policy_arn = aws_iam_policy.developer.arn
}

###############################################################################
# OIDC Federated Role (for service-to-service token exchange)
###############################################################################

resource "aws_iam_role" "oidc_federated" {
  count                = var.enable_oidc ? 1 : 0
  name                 = "${var.prefix}-oidc-federated"
  max_session_duration = var.max_session_duration

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.onprem[0].arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${var.oidc_provider_url}:aud" = var.oidc_client_ids
          }
        }
      }
    ]
  })

  tags = merge(var.tags, {
    FederationRole = "oidc-service"
  })
}

###############################################################################
# CloudTrail – Audit federated sign-in events
###############################################################################

resource "aws_cloudwatch_log_group" "federation_audit" {
  name              = "/aws/federation/audit"
  retention_in_days = 365

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "failed_federation" {
  alarm_name          = "${var.prefix}-failed-federation-attempts"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "FailedFederationAttempts"
  namespace           = "HybridIdentity"
  period              = 300
  statistic           = "Sum"
  threshold           = 10
  alarm_description   = "Alert on excessive failed federation attempts"

  alarm_actions = var.sns_alarm_topic_arns

  tags = var.tags
}
