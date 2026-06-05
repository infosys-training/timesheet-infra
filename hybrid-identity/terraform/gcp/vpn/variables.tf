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

variable "network_id" {
  description = "VPC network ID for the VPN gateway"
  type        = string
}

variable "cloud_router_asn" {
  description = "GCP Cloud Router BGP ASN"
  type        = number
  default     = 64513
}

variable "advertised_range" {
  description = "IP range to advertise from GCP to on-prem"
  type        = string
  default     = "10.150.0.0/24"
}

variable "onprem_redundancy_type" {
  description = "On-prem VPN redundancy type (SINGLE_IP_INTERNALLY_REDUNDANT, TWO_IPS_REDUNDANCY, FOUR_IPS_REDUNDANCY)"
  type        = string
  default     = "TWO_IPS_REDUNDANCY"
}

variable "onprem_vpn_ips" {
  description = "On-prem VPN endpoint public IPs"
  type        = list(string)
}

variable "vpn_shared_secrets" {
  description = "Pre-shared keys for each VPN tunnel"
  type        = list(string)
  sensitive   = true
}

variable "bgp_interface_ranges" {
  description = "BGP interface IP ranges (/30) for each tunnel"
  type        = list(string)
  default     = ["169.254.1.1/30", "169.254.1.5/30"]
}

variable "bgp_peer_ips" {
  description = "On-prem BGP peer IPs for each tunnel"
  type        = list(string)
  default     = ["169.254.1.2", "169.254.1.6"]
}

variable "onprem_bgp_asn" {
  description = "On-prem BGP ASN"
  type        = number
  default     = 65000
}

variable "onprem_cidrs" {
  description = "On-prem CIDRs for firewall rules"
  type        = list(string)
  default     = ["10.0.0.0/8"]
}
