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

variable "saml_idp_metadata_xml" {
  description = "SAML IdP metadata XML from on-prem AD FS"
  type        = string
}

variable "attribute_condition" {
  description = "CEL expression to restrict which identities can authenticate"
  type        = string
  default     = ""
}

variable "enable_oidc" {
  description = "Enable OIDC provider in addition to SAML"
  type        = bool
  default     = false
}

variable "oidc_issuer_uri" {
  description = "OIDC issuer URI for on-prem IdP"
  type        = string
  default     = ""
}

variable "oidc_audiences" {
  description = "Allowed audiences for OIDC tokens"
  type        = list(string)
  default     = []
}

variable "workload_service_accounts" {
  description = "Map of service accounts for on-prem workloads to impersonate"
  type = map(object({
    display_name        = string
    onprem_service_name = string
    roles               = list(string)
  }))
  default = {}
}
