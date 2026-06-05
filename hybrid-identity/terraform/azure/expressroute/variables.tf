variable "prefix" {
  description = "Resource name prefix"
  type        = string
  default     = "hybrid"
}

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "Existing resource group for hybrid identity resources"
  type        = string
}

variable "vnet_name" {
  description = "Existing VNet name to attach the gateway to"
  type        = string
}

variable "gateway_subnet_prefix" {
  description = "CIDR for the GatewaySubnet"
  type        = string
  default     = "10.100.255.0/27"
}

variable "service_provider_name" {
  description = "ExpressRoute service provider name"
  type        = string
  default     = "Equinix"
}

variable "peering_location" {
  description = "ExpressRoute peering location"
  type        = string
  default     = "Washington DC"
}

variable "bandwidth_mbps" {
  description = "ExpressRoute bandwidth in Mbps"
  type        = number
  default     = 200
}

variable "expressroute_tier" {
  description = "ExpressRoute SKU tier (Standard or Premium)"
  type        = string
  default     = "Standard"
}

variable "expressroute_family" {
  description = "ExpressRoute SKU family (MeteredData or UnlimitedData)"
  type        = string
  default     = "MeteredData"
}

variable "peer_asn" {
  description = "On-prem BGP ASN"
  type        = number
  default     = 65000
}

variable "primary_peer_prefix" {
  description = "Primary peer address prefix (/30)"
  type        = string
  default     = "172.16.0.0/30"
}

variable "secondary_peer_prefix" {
  description = "Secondary peer address prefix (/30)"
  type        = string
  default     = "172.16.0.4/30"
}

variable "vlan_id" {
  description = "VLAN ID for ExpressRoute peering"
  type        = number
  default     = 100
}

variable "advertised_public_prefixes" {
  description = "Public prefixes to advertise over Microsoft peering"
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
