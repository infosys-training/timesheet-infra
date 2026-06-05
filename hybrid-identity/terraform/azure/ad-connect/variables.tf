variable "prefix" {
  description = "Resource name prefix"
  type        = string
  default     = "hybrid"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "eastus2"
}

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "tenant_id" {
  description = "Azure AD tenant ID"
  type        = string
}

variable "vnet_address_space" {
  description = "CIDR for the AD Connect VNet"
  type        = string
  default     = "10.100.0.0/16"
}

variable "subnet_address_prefix" {
  description = "CIDR for the AD Connect subnet"
  type        = string
  default     = "10.100.1.0/24"
}

variable "onprem_cidr" {
  description = "On-premises network CIDR (for NSG rules)"
  type        = string
  default     = "10.0.0.0/8"
}

variable "vm_size" {
  description = "VM size for AD Connect server"
  type        = string
  default     = "Standard_D4s_v3"
}

variable "admin_username" {
  description = "Admin username for the AD Connect VM"
  type        = string
  default     = "adadmin"
}

variable "admin_password" {
  description = "Admin password for the AD Connect VM"
  type        = string
  sensitive   = true
}

variable "conditional_access_state" {
  description = "State of the conditional access policy (enabled, disabled, enabledForReportingButNotEnforced)"
  type        = string
  default     = "enabledForReportingButNotEnforced"
}

variable "conditional_access_groups" {
  description = "Azure AD group object IDs to target with conditional access"
  type        = list(string)
  default     = []
}

variable "excluded_app_ids" {
  description = "Application IDs excluded from conditional access"
  type        = list(string)
  default     = []
}

variable "corporate_ip_ranges" {
  description = "Corporate IP ranges (CIDR) for named location"
  type        = list(string)
  default     = ["203.0.113.0/24"]
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default = {
    Environment = "hybrid-identity"
    ManagedBy   = "terraform"
  }
}
