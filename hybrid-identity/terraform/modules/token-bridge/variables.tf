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

variable "saml_provider_arn" {
  description = "ARN of the SAML identity provider"
  type        = string
}

variable "role_mappings" {
  description = "Map of SAML group/role attribute values to IAM role ARNs"
  type        = map(string)
  default     = {}
}

variable "default_role_arn" {
  description = "Default IAM role ARN when no role mapping matches"
  type        = string
  default     = ""
}

variable "session_duration" {
  description = "STS session duration in seconds"
  type        = number
  default     = 3600
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default = {
    Environment = "hybrid-identity"
    ManagedBy   = "terraform"
  }
}
