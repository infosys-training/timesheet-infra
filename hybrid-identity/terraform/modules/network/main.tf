###############################################################################
# Network Module – Shared VPN/Tunnel Configuration for Identity Traffic
#
# Reusable module for establishing secure connectivity between on-prem
# identity infrastructure and cloud providers.
#
# Outputs standardized CIDRs, security group rules, and firewall configs
# that other modules reference.
###############################################################################

terraform {
  required_version = ">= 1.5"
}

###############################################################################
# Local values – AD/Identity protocol ports
###############################################################################

locals {
  # Standard ports required for AD communication
  ad_tcp_ports = [
    { port = 389, description = "LDAP" },
    { port = 636, description = "LDAPS" },
    { port = 88, description = "Kerberos" },
    { port = 53, description = "DNS" },
    { port = 445, description = "SMB/CIFS" },
    { port = 135, description = "RPC Endpoint Mapper" },
    { port = 3268, description = "Global Catalog" },
    { port = 3269, description = "Global Catalog SSL" },
    { port = 464, description = "Kerberos Password Change" },
  ]

  ad_udp_ports = [
    { port = 389, description = "LDAP" },
    { port = 88, description = "Kerberos" },
    { port = 53, description = "DNS" },
    { port = 464, description = "Kerberos Password Change" },
  ]

  # Identity provider endpoints (HTTPS)
  idp_ports = [
    { port = 443, description = "HTTPS (SAML/OIDC/SCIM)" },
    { port = 8443, description = "HTTPS Alt (some IdPs)" },
  ]

  # CIDR aggregation
  all_cloud_cidrs = concat(
    var.azure_cidrs,
    var.aws_cidrs,
    var.gcp_cidrs,
  )
}

###############################################################################
# Outputs – Consumed by provider-specific network configs
###############################################################################

output "ad_tcp_ports" {
  description = "TCP ports required for AD communication"
  value       = local.ad_tcp_ports
}

output "ad_udp_ports" {
  description = "UDP ports required for AD communication"
  value       = local.ad_udp_ports
}

output "idp_ports" {
  description = "Ports for IdP communication (SAML/OIDC)"
  value       = local.idp_ports
}

output "all_cloud_cidrs" {
  description = "All cloud provider CIDRs for firewall rules"
  value       = local.all_cloud_cidrs
}

output "onprem_cidrs" {
  description = "On-premises CIDRs"
  value       = var.onprem_cidrs
}

output "dns_server_ips" {
  description = "On-prem DNS server IPs for DHCP/resolver configuration"
  value       = var.dns_server_ips
}

output "ad_domain_name" {
  description = "Active Directory domain name"
  value       = var.ad_domain_name
}
