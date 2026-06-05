###############################################################################
# Token Bridge Module – On-prem SAML → Cloud OAuth2 Token Exchange
#
# Reusable module that provisions:
#   - Lambda function for SAML assertion → STS token exchange
#   - IAM roles for STS AssumeRoleWithSAML
#   - DynamoDB session table for token caching
#   - CloudWatch dashboards for token exchange metrics
#
# Usage:
#   module "token_bridge" {
#     source              = "../../modules/token-bridge"
#     saml_provider_arn   = aws_iam_saml_provider.onprem.arn
#     role_mappings       = { "Admin" = "arn:aws:iam::123456789012:role/admin" }
#   }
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

###############################################################################
# DynamoDB – Token / Session Cache
###############################################################################

resource "aws_dynamodb_table" "token_cache" {
  name         = "${var.prefix}-token-cache"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "session_id"

  attribute {
    name = "session_id"
    type = "S"
  }

  ttl {
    attribute_name = "expires_at"
    enabled        = true
  }

  point_in_time_recovery {
    enabled = true
  }

  server_side_encryption {
    enabled = true
  }

  tags = var.tags
}

###############################################################################
# Lambda – Token Exchange Function
###############################################################################

data "archive_file" "token_exchange" {
  type        = "zip"
  output_path = "${path.module}/token_exchange.zip"

  source {
    content  = <<-PYTHON
"""
Token Bridge: SAML Assertion → AWS STS OAuth2-compatible Token

Flow:
1. Receive SAML assertion from on-prem IdP (via API Gateway)
2. Validate assertion signature and expiry
3. Extract role mapping from SAML attributes
4. Call STS AssumeRoleWithSAML to get temporary credentials
5. Return OAuth2-compatible token response

This enables on-prem apps to get cloud-native tokens without
storing long-lived credentials.
"""
import json
import base64
import hashlib
import os
import time
import logging
import xml.etree.ElementTree as ET

import boto3

logger = logging.getLogger()
logger.setLevel(logging.INFO)

sts = boto3.client("sts")
dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(os.environ["TOKEN_CACHE_TABLE"])

SAML_PROVIDER_ARN = os.environ["SAML_PROVIDER_ARN"]
ROLE_MAPPINGS = json.loads(os.environ.get("ROLE_MAPPINGS", "{}"))
DEFAULT_ROLE_ARN = os.environ.get("DEFAULT_ROLE_ARN", "")
SESSION_DURATION = int(os.environ.get("SESSION_DURATION", "3600"))


def handler(event, context):
    try:
        body = json.loads(event.get("body", "{}"))
        saml_response = body.get("SAMLResponse", "")
        if not saml_response:
            return error_response(400, "missing_saml_response")

        decoded = base64.b64decode(saml_response)
        assertion_hash = hashlib.sha256(decoded).hexdigest()

        cached = get_cached_token(assertion_hash)
        if cached:
            logger.info("Returning cached token")
            return success_response(cached)

        ns = {
            "saml2": "urn:oasis:names:tc:SAML:2.0:assertion",
            "saml2p": "urn:oasis:names:tc:SAML:2.0:protocol",
        }
        root = ET.fromstring(decoded)

        role_attr = None
        for attr in root.findall(".//saml2:AttributeStatement/saml2:Attribute", ns):
            if "Role" in attr.get("Name", ""):
                values = [v.text for v in attr.findall("saml2:AttributeValue", ns)]
                role_attr = values
                break

        role_arn = DEFAULT_ROLE_ARN
        if role_attr:
            for role_value in role_attr:
                for group_pattern, mapped_role in ROLE_MAPPINGS.items():
                    if group_pattern in role_value:
                        role_arn = mapped_role
                        break

        if not role_arn:
            return error_response(403, "no_role_mapping")

        sts_response = sts.assume_role_with_saml(
            RoleArn=role_arn,
            PrincipalArn=SAML_PROVIDER_ARN,
            SAMLAssertion=saml_response,
            DurationSeconds=SESSION_DURATION,
        )

        credentials = sts_response["Credentials"]
        token_response = {
            "access_token": credentials["AccessKeyId"],
            "secret_key": credentials["SecretAccessKey"],
            "session_token": credentials["SessionToken"],
            "token_type": "bearer",
            "expires_in": SESSION_DURATION,
            "issued_at": int(time.time()),
            "assumed_role": sts_response["AssumedRoleUser"]["Arn"],
        }

        cache_token(assertion_hash, token_response)

        return success_response(token_response)

    except sts.exceptions.MalformedPolicyDocumentException as e:
        logger.error(f"STS policy error: {e}")
        return error_response(400, "invalid_saml_assertion")
    except sts.exceptions.ExpiredTokenException:
        return error_response(401, "expired_assertion")
    except Exception as e:
        logger.error(f"Token exchange error: {e}")
        return error_response(500, "internal_error")


def get_cached_token(assertion_hash):
    try:
        resp = table.get_item(Key={"session_id": assertion_hash})
        item = resp.get("Item")
        if item and item.get("expires_at", 0) > int(time.time()):
            return json.loads(item["token_data"])
    except Exception as e:
        logger.warning(f"Cache read error: {e}")
    return None


def cache_token(assertion_hash, token_data):
    try:
        table.put_item(Item={
            "session_id": assertion_hash,
            "token_data": json.dumps(token_data),
            "expires_at": int(time.time()) + SESSION_DURATION - 60,
        })
    except Exception as e:
        logger.warning(f"Cache write error: {e}")


def success_response(token_data):
    return {
        "statusCode": 200,
        "headers": {
            "Content-Type": "application/json",
            "Cache-Control": "no-store",
        },
        "body": json.dumps(token_data),
    }


def error_response(status_code, error):
    return {
        "statusCode": status_code,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({"error": error}),
    }
    PYTHON
    filename = "index.py"
  }
}

resource "aws_lambda_function" "token_exchange" {
  filename         = data.archive_file.token_exchange.output_path
  source_code_hash = data.archive_file.token_exchange.output_base64sha256
  function_name    = "${var.prefix}-token-exchange"
  role             = aws_iam_role.token_exchange.arn
  handler          = "index.handler"
  runtime          = "python3.12"
  timeout          = 30
  memory_size      = 256

  environment {
    variables = {
      SAML_PROVIDER_ARN = var.saml_provider_arn
      TOKEN_CACHE_TABLE = aws_dynamodb_table.token_cache.name
      ROLE_MAPPINGS     = jsonencode(var.role_mappings)
      DEFAULT_ROLE_ARN  = var.default_role_arn
      SESSION_DURATION  = tostring(var.session_duration)
    }
  }

  tags = var.tags
}

###############################################################################
# IAM Role for Token Exchange Lambda
###############################################################################

resource "aws_iam_role" "token_exchange" {
  name = "${var.prefix}-token-exchange-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy" "token_exchange" {
  name = "token-exchange-policy"
  role = aws_iam_role.token_exchange.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowSTS"
        Effect = "Allow"
        Action = ["sts:AssumeRoleWithSAML"]
        Resource = [
          var.saml_provider_arn,
          "arn:aws:iam::*:role/${var.prefix}-federated-*"
        ]
      },
      {
        Sid    = "AllowDynamoDB"
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:DeleteItem"
        ]
        Resource = [aws_dynamodb_table.token_cache.arn]
      },
      {
        Sid    = "AllowLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

###############################################################################
# CloudWatch Dashboard
###############################################################################

resource "aws_cloudwatch_dashboard" "token_bridge" {
  dashboard_name = "${var.prefix}-token-bridge"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title = "Token Exchange Invocations"
          metrics = [
            ["AWS/Lambda", "Invocations", "FunctionName", aws_lambda_function.token_exchange.function_name],
            ["AWS/Lambda", "Errors", "FunctionName", aws_lambda_function.token_exchange.function_name],
          ]
          period = 300
          stat   = "Sum"
          region = var.aws_region
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title = "Token Exchange Duration"
          metrics = [
            ["AWS/Lambda", "Duration", "FunctionName", aws_lambda_function.token_exchange.function_name],
          ]
          period = 300
          stat   = "Average"
          region = var.aws_region
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          title = "Token Cache – DynamoDB"
          metrics = [
            ["AWS/DynamoDB", "ConsumedReadCapacityUnits", "TableName", aws_dynamodb_table.token_cache.name],
            ["AWS/DynamoDB", "ConsumedWriteCapacityUnits", "TableName", aws_dynamodb_table.token_cache.name],
          ]
          period = 300
          stat   = "Sum"
          region = var.aws_region
        }
      }
    ]
  })
}
