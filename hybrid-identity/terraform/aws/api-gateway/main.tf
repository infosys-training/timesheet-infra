###############################################################################
# AWS API Gateway – Token validation for hybrid identity
#
# Configures an API Gateway that:
#   - Validates on-prem SAML assertions / JWT tokens at the edge
#   - Exchanges validated tokens for AWS STS credentials downstream
#   - Provides a unified entry point for hybrid-authenticated API calls
#
# Pattern: TOKEN BRIDGE – API GW validates on-prem token → issues cloud token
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
data "aws_region" "current" {}

###############################################################################
# API Gateway (HTTP API v2)
###############################################################################

resource "aws_apigatewayv2_api" "token_bridge" {
  name          = "${var.prefix}-token-bridge"
  protocol_type = "HTTP"
  description   = "API Gateway for hybrid identity token validation and exchange"

  cors_configuration {
    allow_origins = var.cors_allow_origins
    allow_methods = ["GET", "POST", "OPTIONS"]
    allow_headers = ["Authorization", "Content-Type", "X-SAML-Assertion"]
    max_age       = 3600
  }

  tags = var.tags
}

###############################################################################
# JWT Authorizer – Validates tokens from on-prem OIDC IdP
###############################################################################

resource "aws_apigatewayv2_authorizer" "jwt" {
  api_id           = aws_apigatewayv2_api.token_bridge.id
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]
  name             = "${var.prefix}-jwt-authorizer"

  jwt_configuration {
    audience = var.jwt_audiences
    issuer   = var.jwt_issuer_url
  }
}

###############################################################################
# Lambda Authorizer – Validates SAML assertions
###############################################################################

resource "aws_apigatewayv2_authorizer" "saml" {
  api_id                            = aws_apigatewayv2_api.token_bridge.id
  authorizer_type                   = "REQUEST"
  authorizer_uri                    = aws_lambda_function.saml_validator.invoke_arn
  authorizer_payload_format_version = "2.0"
  identity_sources                  = ["$request.header.X-SAML-Assertion"]
  name                              = "${var.prefix}-saml-authorizer"
  authorizer_result_ttl_in_seconds  = 300
}

###############################################################################
# Lambda – SAML Assertion Validator
###############################################################################

data "archive_file" "saml_validator" {
  type        = "zip"
  output_path = "${path.module}/saml_validator.zip"

  source {
    content  = <<-PYTHON
import json
import base64
import xml.etree.ElementTree as ET
import os
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)

TRUSTED_ISSUERS = os.environ.get("TRUSTED_ISSUERS", "").split(",")
AUDIENCE = os.environ.get("EXPECTED_AUDIENCE", "")

def handler(event, context):
    """Validate SAML assertion from on-prem IdP and return IAM policy."""
    try:
        saml_assertion = event.get("headers", {}).get("x-saml-assertion", "")
        if not saml_assertion:
            return generate_policy("Deny", event)

        decoded = base64.b64decode(saml_assertion)
        root = ET.fromstring(decoded)

        ns = {
            "saml2": "urn:oasis:names:tc:SAML:2.0:assertion",
            "saml2p": "urn:oasis:names:tc:SAML:2.0:protocol",
        }

        issuer = root.find(".//saml2:Issuer", ns)
        if issuer is None or issuer.text not in TRUSTED_ISSUERS:
            logger.warning(f"Untrusted issuer: {issuer.text if issuer is not None else 'None'}")
            return generate_policy("Deny", event)

        conditions = root.find(".//saml2:Conditions", ns)
        if conditions is not None:
            audience_el = conditions.find(".//saml2:AudienceRestriction/saml2:Audience", ns)
            if audience_el is not None and audience_el.text != AUDIENCE:
                logger.warning(f"Audience mismatch: {audience_el.text}")
                return generate_policy("Deny", event)

        subject = root.find(".//saml2:Subject/saml2:NameID", ns)
        principal_id = subject.text if subject is not None else "unknown"

        attrs = {}
        for attr_stmt in root.findall(".//saml2:AttributeStatement/saml2:Attribute", ns):
            name = attr_stmt.get("Name", "")
            values = [v.text for v in attr_stmt.findall("saml2:AttributeValue", ns)]
            attrs[name] = values

        logger.info(f"Authenticated: {principal_id}, attributes: {json.dumps(attrs)}")

        return generate_policy("Allow", event, principal_id, attrs)

    except Exception as e:
        logger.error(f"SAML validation error: {str(e)}")
        return generate_policy("Deny", event)

def generate_policy(effect, event, principal_id="anonymous", context_attrs=None):
    route_arn = event.get("routeArn", "*")
    policy = {
        "principalId": principal_id,
        "policyDocument": {
            "Version": "2012-10-17",
            "Statement": [{
                "Action": "execute-api:Invoke",
                "Effect": effect,
                "Resource": route_arn,
            }],
        },
    }
    if context_attrs:
        policy["context"] = {
            k: ",".join(v) if isinstance(v, list) else str(v)
            for k, v in context_attrs.items()
        }
    return policy
    PYTHON
    filename = "index.py"
  }
}

resource "aws_lambda_function" "saml_validator" {
  filename         = data.archive_file.saml_validator.output_path
  source_code_hash = data.archive_file.saml_validator.output_base64sha256
  function_name    = "${var.prefix}-saml-validator"
  role             = aws_iam_role.saml_validator.arn
  handler          = "index.handler"
  runtime          = "python3.12"
  timeout          = 10
  memory_size      = 128

  environment {
    variables = {
      TRUSTED_ISSUERS   = join(",", var.trusted_saml_issuers)
      EXPECTED_AUDIENCE = var.saml_audience
    }
  }

  tags = var.tags
}

resource "aws_iam_role" "saml_validator" {
  name = "${var.prefix}-saml-validator-role"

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

resource "aws_iam_role_policy_attachment" "saml_validator_logs" {
  role       = aws_iam_role.saml_validator.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_permission" "apigw" {
  statement_id  = "AllowAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.saml_validator.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.token_bridge.execution_arn}/*"
}

###############################################################################
# Routes
###############################################################################

# Token exchange endpoint (SAML → OAuth2)
resource "aws_apigatewayv2_route" "token_exchange" {
  api_id             = aws_apigatewayv2_api.token_bridge.id
  route_key          = "POST /auth/token-exchange"
  authorization_type = "CUSTOM"
  authorizer_id      = aws_apigatewayv2_authorizer.saml.id
  target             = "integrations/${aws_apigatewayv2_integration.token_exchange.id}"
}

# Protected API (JWT-authenticated)
resource "aws_apigatewayv2_route" "protected_api" {
  api_id             = aws_apigatewayv2_api.token_bridge.id
  route_key          = "ANY /api/{proxy+}"
  authorization_type = "JWT"
  authorizer_id      = aws_apigatewayv2_authorizer.jwt.id
  target             = "integrations/${aws_apigatewayv2_integration.backend.id}"
}

# Health check (no auth)
resource "aws_apigatewayv2_route" "health" {
  api_id    = aws_apigatewayv2_api.token_bridge.id
  route_key = "GET /health"
  target    = "integrations/${aws_apigatewayv2_integration.backend.id}"
}

###############################################################################
# Integrations
###############################################################################

resource "aws_apigatewayv2_integration" "token_exchange" {
  api_id                 = aws_apigatewayv2_api.token_bridge.id
  integration_type       = "AWS_PROXY"
  integration_uri        = var.token_exchange_lambda_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_integration" "backend" {
  api_id                 = aws_apigatewayv2_api.token_bridge.id
  integration_type       = "HTTP_PROXY"
  integration_uri        = var.backend_url
  integration_method     = "ANY"
  payload_format_version = "1.0"
}

###############################################################################
# Stage (with auto-deploy)
###############################################################################

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.token_bridge.id
  name        = "$default"
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gateway.arn
    format = jsonencode({
      requestId      = "$context.requestId"
      ip             = "$context.identity.sourceIp"
      requestTime    = "$context.requestTime"
      httpMethod     = "$context.httpMethod"
      routeKey       = "$context.routeKey"
      status         = "$context.status"
      protocol       = "$context.protocol"
      responseLength = "$context.responseLength"
      authorizer     = "$context.authorizer.error"
    })
  }

  tags = var.tags
}

resource "aws_cloudwatch_log_group" "api_gateway" {
  name              = "/aws/apigateway/${var.prefix}-token-bridge"
  retention_in_days = 90

  tags = var.tags
}
