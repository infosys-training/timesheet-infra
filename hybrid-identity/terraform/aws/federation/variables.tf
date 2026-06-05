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

variable "saml_metadata_document" {
  description = "SAML metadata XML document from on-prem IdP (AD FS, Okta, etc.)"
  type        = string
}

variable "enable_oidc" {
  description = "Enable OIDC identity provider in addition to SAML"
  type        = bool
  default     = false
}

variable "oidc_provider_url" {
  description = "OIDC provider URL (issuer)"
  type        = string
  default     = ""
}

variable "oidc_client_ids" {
  description = "OIDC client IDs (audiences)"
  type        = list(string)
  default     = []
}

variable "oidc_thumbprints" {
  description = "TLS certificate thumbprints for the OIDC provider"
  type        = list(string)
  default     = []
}

variable "max_session_duration" {
  description = "Maximum session duration for federated roles (seconds)"
  type        = number
  default     = 28800 # 8 hours
}

variable "admin_saml_subjects" {
  description = "SAML subject patterns that map to admin role"
  type        = list(string)
  default     = ["*@admin.example.com"]
}

variable "developer_saml_subjects" {
  description = "SAML subject patterns that map to developer role"
  type        = list(string)
  default     = ["*@dev.example.com"]
}

variable "allowed_regions" {
  description = "AWS regions allowed for developer role"
  type        = list(string)
  default     = ["us-east-1", "us-west-2"]
}

variable "sns_alarm_topic_arns" {
  description = "SNS topic ARNs for security alarms"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default = {
    Environment = "hybrid-identity"
    ManagedBy   = "terraform"
  }
}
