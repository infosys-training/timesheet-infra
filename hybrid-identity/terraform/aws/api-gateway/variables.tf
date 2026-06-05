variable "prefix" {
  description = "Resource name prefix"
  type        = string
  default     = "hybrid"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "jwt_issuer_url" {
  description = "OIDC issuer URL for JWT validation (on-prem IdP)"
  type        = string
}

variable "jwt_audiences" {
  description = "Expected JWT audiences"
  type        = list(string)
}

variable "trusted_saml_issuers" {
  description = "Trusted SAML issuer entity IDs"
  type        = list(string)
}

variable "saml_audience" {
  description = "Expected SAML audience restriction"
  type        = string
  default     = "urn:amazon:webservices"
}

variable "token_exchange_lambda_arn" {
  description = "ARN of the token exchange Lambda function"
  type        = string
}

variable "backend_url" {
  description = "Backend service URL for proxied requests"
  type        = string
  default     = "http://localhost:3000"
}

variable "cors_allow_origins" {
  description = "Allowed CORS origins"
  type        = list(string)
  default     = ["*"]
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default = {
    Environment = "hybrid-identity"
    ManagedBy   = "terraform"
  }
}
