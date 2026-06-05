variable "prefix" {
  description = "Resource name prefix"
  type        = string
  default     = "hybrid"
}

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "organization_id" {
  description = "GCP organization ID (numeric)"
  type        = string
  default     = ""
}

variable "saml_idp_metadata_xml" {
  description = "SAML IdP metadata XML from on-prem AD FS"
  type        = string
}

variable "attribute_condition" {
  description = "CEL expression to restrict which identities can authenticate"
  type        = string
  default     = ""
}

variable "session_duration_seconds" {
  description = "Workforce pool session duration in seconds"
  type        = number
  default     = 28800 # 8 hours
}

variable "enable_oidc_provider" {
  description = "Enable OIDC provider in addition to SAML"
  type        = bool
  default     = false
}

variable "oidc_issuer_uri" {
  description = "OIDC issuer URI for on-prem IdP"
  type        = string
  default     = ""
}

variable "oidc_client_id" {
  description = "OIDC client ID registered with on-prem IdP"
  type        = string
  default     = ""
}

variable "create_gcds_key" {
  description = "Create a service account key for the GCDS agent (prefer Workload Identity where possible)"
  type        = bool
  default     = false
}

variable "allowed_domains" {
  description = "Allowed domains for organization policy"
  type        = list(string)
  default     = []
}

variable "workforce_viewer_roles" {
  description = "IAM roles to grant workforce pool users"
  type        = list(string)
  default     = ["roles/viewer"]
}

variable "subnet_cidr" {
  description = "CIDR for the identity sync subnet"
  type        = string
  default     = "10.150.0.0/24"
}
