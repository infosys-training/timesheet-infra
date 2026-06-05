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

variable "vpc_id" {
  description = "VPC ID where the AD Connector resides"
  type        = string
}

variable "route_table_ids" {
  description = "Route table IDs to propagate Direct Connect routes to"
  type        = list(string)
  default     = []
}

variable "amazon_side_asn" {
  description = "Amazon-side BGP ASN for the gateway"
  type        = number
  default     = 64512
}

variable "customer_bgp_asn" {
  description = "Customer-side (on-prem) BGP ASN"
  type        = number
  default     = 65000
}

variable "allowed_prefixes" {
  description = "On-prem CIDR prefixes allowed through Direct Connect"
  type        = list(string)
  default     = ["10.0.0.0/8"]
}

variable "dx_connection_id" {
  description = "Direct Connect physical connection ID (leave empty if not yet provisioned)"
  type        = string
  default     = ""
}

variable "vlan_id" {
  description = "VLAN ID for the virtual interface"
  type        = number
  default     = 100
}

variable "amazon_address" {
  description = "Amazon-side BGP peer address (/30)"
  type        = string
  default     = "169.254.100.1/30"
}

variable "customer_address" {
  description = "Customer-side BGP peer address (/30)"
  type        = string
  default     = "169.254.100.2/30"
}

variable "onprem_vpn_endpoint_ip" {
  description = "On-prem VPN concentrator public IP (for VPN failover)"
  type        = string
}

variable "sns_alarm_topic_arns" {
  description = "SNS topic ARNs for alarms"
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
