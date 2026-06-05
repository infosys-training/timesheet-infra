variable "prefix" {
  description = "Resource name prefix"
  type        = string
  default     = "hybrid"
}

variable "tenant_id" {
  description = "Azure AD tenant ID"
  type        = string
}

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus2"
}

variable "saml_entity_id" {
  description = "SAML Entity ID (audience URI) for the SP"
  type        = string
  default     = "urn:hybrid:onprem:federation"
}

variable "saml_reply_urls" {
  description = "SAML Assertion Consumer Service URLs"
  type        = list(string)
  default     = ["https://app.example.com/auth/saml/callback"]
}

variable "app_homepage_url" {
  description = "Application homepage URL"
  type        = string
  default     = "https://app.example.com"
}

variable "saml_relay_state" {
  description = "Default SAML relay state"
  type        = string
  default     = ""
}

variable "require_assignment" {
  description = "Require user/group assignment to access the app"
  type        = bool
  default     = true
}

variable "certificate_end_date" {
  description = "End date for the SAML signing certificate (RFC3339)"
  type        = string
  default     = "2026-12-31T23:59:59Z"
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default = {
    Environment = "hybrid-identity"
    ManagedBy   = "terraform"
  }
}
