###############################################################################
# GCP Cloud VPN / Interconnect – Private connectivity for directory sync
#
# Provisions:
#   - HA VPN Gateway
#   - External VPN Gateway (on-prem endpoint)
#   - VPN tunnels with BGP sessions
#   - Cloud Router for dynamic routing
###############################################################################

terraform {
  required_version = ">= 1.5"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.10"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

###############################################################################
# Cloud Router
###############################################################################

resource "google_compute_router" "hybrid" {
  name    = "${var.prefix}-hybrid-router"
  region  = var.region
  network = var.network_id

  bgp {
    asn            = var.cloud_router_asn
    advertise_mode = "CUSTOM"

    advertised_ip_ranges {
      range       = var.advertised_range
      description = "Identity sync subnet"
    }
  }
}

###############################################################################
# HA VPN Gateway
###############################################################################

resource "google_compute_ha_vpn_gateway" "hybrid" {
  name    = "${var.prefix}-ha-vpn-gw"
  region  = var.region
  network = var.network_id
}

###############################################################################
# External (on-prem) VPN Gateway
###############################################################################

resource "google_compute_external_vpn_gateway" "onprem" {
  name            = "${var.prefix}-onprem-vpn-gw"
  redundancy_type = var.onprem_redundancy_type
  description     = "On-prem VPN endpoint for hybrid identity traffic"

  dynamic "interface" {
    for_each = var.onprem_vpn_ips
    content {
      id         = interface.key
      ip_address = interface.value
    }
  }
}

###############################################################################
# VPN Tunnels
###############################################################################

resource "google_compute_vpn_tunnel" "tunnel" {
  count = length(var.onprem_vpn_ips)

  name                            = "${var.prefix}-vpn-tunnel-${count.index}"
  region                          = var.region
  vpn_gateway                     = google_compute_ha_vpn_gateway.hybrid.id
  vpn_gateway_interface           = count.index
  peer_external_gateway           = google_compute_external_vpn_gateway.onprem.id
  peer_external_gateway_interface = count.index
  shared_secret                   = var.vpn_shared_secrets[count.index]
  router                          = google_compute_router.hybrid.id
  ike_version                     = 2
}

###############################################################################
# BGP Sessions
###############################################################################

resource "google_compute_router_interface" "tunnel" {
  count = length(var.onprem_vpn_ips)

  name       = "${var.prefix}-bgp-if-${count.index}"
  router     = google_compute_router.hybrid.name
  region     = var.region
  ip_range   = var.bgp_interface_ranges[count.index]
  vpn_tunnel = google_compute_vpn_tunnel.tunnel[count.index].name
}

resource "google_compute_router_peer" "tunnel" {
  count = length(var.onprem_vpn_ips)

  name                      = "${var.prefix}-bgp-peer-${count.index}"
  router                    = google_compute_router.hybrid.name
  region                    = var.region
  peer_ip_address           = var.bgp_peer_ips[count.index]
  peer_asn                  = var.onprem_bgp_asn
  advertised_route_priority = 100
  interface                 = google_compute_router_interface.tunnel[count.index].name
}

###############################################################################
# Firewall – Allow VPN traffic for identity sync
###############################################################################

resource "google_compute_firewall" "vpn_identity" {
  name    = "${var.prefix}-vpn-identity-traffic"
  network = var.network_id

  allow {
    protocol = "tcp"
    ports    = ["389", "636", "88", "53", "443", "445", "3268", "3269"]
  }

  allow {
    protocol = "udp"
    ports    = ["389", "88", "53"]
  }

  direction     = "INGRESS"
  source_ranges = var.onprem_cidrs
  target_tags   = ["identity-sync"]
}
