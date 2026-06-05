variable "onprem_cidrs" {
  description = "On-premises network CIDRs"
  type        = list(string)
  default     = ["10.0.0.0/8"]
}

variable "azure_cidrs" {
  description = "Azure VNet CIDRs for hybrid identity"
  type        = list(string)
  default     = ["10.100.0.0/16"]
}

variable "aws_cidrs" {
  description = "AWS VPC CIDRs for hybrid identity"
  type        = list(string)
  default     = ["10.200.0.0/16"]
}

variable "gcp_cidrs" {
  description = "GCP subnet CIDRs for hybrid identity"
  type        = list(string)
  default     = ["10.150.0.0/24"]
}

variable "dns_server_ips" {
  description = "On-prem DNS server / domain controller IPs"
  type        = list(string)
  default     = []
}

variable "ad_domain_name" {
  description = "Active Directory domain name"
  type        = string
  default     = "corp.example.com"
}
