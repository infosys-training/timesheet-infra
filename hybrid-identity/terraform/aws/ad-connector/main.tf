###############################################################################
# AWS AD Connector – Directory Service
#
# Connects AWS to an on-prem Active Directory via AD Connector.
# Enables:
#   - AWS SSO with on-prem AD credentials
#   - EC2 domain join
#   - WorkSpaces provisioning from on-prem AD users
#
# Prerequisites:
#   - VPN or Direct Connect to on-prem network
#   - DNS resolution from VPC to on-prem domain controllers
#   - Service account in on-prem AD with delegated join permissions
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

###############################################################################
# Data Sources
###############################################################################

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

###############################################################################
# VPC for AD Connector
###############################################################################

resource "aws_vpc" "ad_connector" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.tags, {
    Name = "${var.prefix}-ad-connector-vpc"
  })
}

resource "aws_subnet" "ad_connector" {
  count             = 2
  vpc_id            = aws_vpc.ad_connector.id
  cidr_block        = var.subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = merge(var.tags, {
    Name = "${var.prefix}-ad-connector-subnet-${count.index + 1}"
  })
}

###############################################################################
# Security Group for AD Connector
###############################################################################

resource "aws_security_group" "ad_connector" {
  name_prefix = "${var.prefix}-ad-connector-"
  vpc_id      = aws_vpc.ad_connector.id
  description = "Security group for AWS AD Connector communication with on-prem AD"

  # Outbound to on-prem AD – LDAP
  egress {
    from_port   = 389
    to_port     = 389
    protocol    = "tcp"
    cidr_blocks = [var.onprem_cidr]
    description = "LDAP to on-prem AD"
  }

  # Outbound to on-prem AD – LDAPS
  egress {
    from_port   = 636
    to_port     = 636
    protocol    = "tcp"
    cidr_blocks = [var.onprem_cidr]
    description = "LDAPS to on-prem AD"
  }

  # Outbound to on-prem AD – Kerberos
  egress {
    from_port   = 88
    to_port     = 88
    protocol    = "tcp"
    cidr_blocks = [var.onprem_cidr]
    description = "Kerberos to on-prem AD"
  }

  egress {
    from_port   = 88
    to_port     = 88
    protocol    = "udp"
    cidr_blocks = [var.onprem_cidr]
    description = "Kerberos UDP to on-prem AD"
  }

  # Outbound – DNS
  egress {
    from_port   = 53
    to_port     = 53
    protocol    = "tcp"
    cidr_blocks = [var.onprem_cidr]
    description = "DNS to on-prem"
  }

  egress {
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = [var.onprem_cidr]
    description = "DNS UDP to on-prem"
  }

  # SMB
  egress {
    from_port   = 445
    to_port     = 445
    protocol    = "tcp"
    cidr_blocks = [var.onprem_cidr]
    description = "SMB to on-prem AD"
  }

  # RPC
  egress {
    from_port   = 135
    to_port     = 135
    protocol    = "tcp"
    cidr_blocks = [var.onprem_cidr]
    description = "RPC to on-prem AD"
  }

  # RPC dynamic ports
  egress {
    from_port   = 49152
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = [var.onprem_cidr]
    description = "RPC dynamic ports to on-prem AD"
  }

  tags = merge(var.tags, {
    Name = "${var.prefix}-ad-connector-sg"
  })

  lifecycle {
    create_before_destroy = true
  }
}

###############################################################################
# DHCP Options – Point DNS at on-prem domain controllers
###############################################################################

resource "aws_vpc_dhcp_options" "ad" {
  domain_name         = var.ad_domain_name
  domain_name_servers = var.dns_server_ips

  tags = merge(var.tags, {
    Name = "${var.prefix}-ad-dhcp-options"
  })
}

resource "aws_vpc_dhcp_options_association" "ad" {
  vpc_id          = aws_vpc.ad_connector.id
  dhcp_options_id = aws_vpc_dhcp_options.ad.id
}

###############################################################################
# AWS Directory Service – AD Connector
###############################################################################

resource "aws_directory_service_directory" "ad_connector" {
  name     = var.ad_domain_name
  password = var.ad_connector_password
  size     = var.ad_connector_size
  type     = "ADConnector"

  connect_settings {
    customer_dns_ips  = var.dns_server_ips
    customer_username = var.ad_service_account
    subnet_ids        = aws_subnet.ad_connector[*].id
    vpc_id            = aws_vpc.ad_connector.id
  }

  tags = merge(var.tags, {
    Name = "${var.prefix}-ad-connector"
  })
}

###############################################################################
# IAM Identity Center (SSO) – Use AD Connector as identity source
###############################################################################

resource "aws_ssoadmin_instance_access_control_attributes" "ad" {
  instance_arn = tolist(data.aws_ssoadmin_instances.main.arns)[0]

  attribute {
    key = "department"
    value {
      source = ["${var.ad_domain_name}|department"]
    }
  }

  attribute {
    key = "title"
    value {
      source = ["${var.ad_domain_name}|title"]
    }
  }
}

data "aws_ssoadmin_instances" "main" {}

###############################################################################
# CloudWatch Monitoring for AD Connector
###############################################################################

resource "aws_cloudwatch_metric_alarm" "ad_connector_health" {
  alarm_name          = "${var.prefix}-ad-connector-health"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 3
  metric_name         = "DirectoryHealthStatus"
  namespace           = "AWS/DirectoryService"
  period              = 300
  statistic           = "Average"
  threshold           = 1
  alarm_description   = "AD Connector health check failed"

  dimensions = {
    DirectoryId = aws_directory_service_directory.ad_connector.id
  }

  alarm_actions = var.sns_alarm_topic_arns

  tags = var.tags
}

###############################################################################
# VPC Flow Logs for audit
###############################################################################

resource "aws_flow_log" "ad_connector" {
  vpc_id               = aws_vpc.ad_connector.id
  traffic_type         = "ALL"
  log_destination_type = "cloud-watch-logs"
  log_destination      = aws_cloudwatch_log_group.flow_logs.arn
  iam_role_arn         = aws_iam_role.flow_logs.arn

  tags = merge(var.tags, {
    Name = "${var.prefix}-ad-connector-flow-logs"
  })
}

resource "aws_cloudwatch_log_group" "flow_logs" {
  name              = "/aws/vpc/ad-connector-flow-logs"
  retention_in_days = 90

  tags = var.tags
}

resource "aws_iam_role" "flow_logs" {
  name = "${var.prefix}-vpc-flow-logs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "vpc-flow-logs.amazonaws.com"
      }
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy" "flow_logs" {
  name = "vpc-flow-logs-policy"
  role = aws_iam_role.flow_logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:DescribeLogGroups",
        "logs:DescribeLogStreams"
      ]
      Effect   = "Allow"
      Resource = "*"
    }]
  })
}
