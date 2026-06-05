###############################################################################
# Azure ExpressRoute – Private connectivity for hybrid identity traffic
#
# Provisions:
#   - ExpressRoute circuit
#   - ExpressRoute gateway in the hybrid identity VNet
#   - VNet gateway connection
#   - Route filters for Azure AD / identity service prefixes
###############################################################################

terraform {
  required_version = ">= 1.5"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.85"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

###############################################################################
# Data Sources
###############################################################################

data "azurerm_resource_group" "hybrid_identity" {
  name = var.resource_group_name
}

data "azurerm_virtual_network" "ad_connect" {
  name                = var.vnet_name
  resource_group_name = var.resource_group_name
}

###############################################################################
# Gateway Subnet (required by ExpressRoute)
###############################################################################

resource "azurerm_subnet" "gateway" {
  name                 = "GatewaySubnet"
  resource_group_name  = data.azurerm_resource_group.hybrid_identity.name
  virtual_network_name = data.azurerm_virtual_network.ad_connect.name
  address_prefixes     = [var.gateway_subnet_prefix]
}

###############################################################################
# ExpressRoute Circuit
###############################################################################

resource "azurerm_express_route_circuit" "hybrid" {
  name                  = "${var.prefix}-expressroute"
  resource_group_name   = data.azurerm_resource_group.hybrid_identity.name
  location              = data.azurerm_resource_group.hybrid_identity.location
  service_provider_name = var.service_provider_name
  peering_location      = var.peering_location
  bandwidth_in_mbps     = var.bandwidth_mbps

  sku {
    tier   = var.expressroute_tier
    family = var.expressroute_family
  }

  tags = var.tags
}

###############################################################################
# ExpressRoute Circuit Peering – Microsoft Peering (for Azure AD traffic)
###############################################################################

resource "azurerm_express_route_circuit_peering" "microsoft" {
  peering_type                  = "MicrosoftPeering"
  express_route_circuit_name    = azurerm_express_route_circuit.hybrid.name
  resource_group_name           = data.azurerm_resource_group.hybrid_identity.name
  peer_asn                      = var.peer_asn
  primary_peer_address_prefix   = var.primary_peer_prefix
  secondary_peer_address_prefix = var.secondary_peer_prefix
  vlan_id                       = var.vlan_id

  microsoft_peering_config {
    advertised_public_prefixes = var.advertised_public_prefixes
  }
}

###############################################################################
# Route Filter – Only allow Azure AD / Identity service routes
###############################################################################

resource "azurerm_route_filter" "identity_services" {
  name                = "${var.prefix}-identity-route-filter"
  resource_group_name = data.azurerm_resource_group.hybrid_identity.name
  location            = data.azurerm_resource_group.hybrid_identity.location

  rule {
    name        = "AllowAzureAD"
    access      = "Allow"
    rule_type   = "Community"
    communities = ["12076:5100"] # Azure Active Directory
  }

  tags = var.tags
}

###############################################################################
# VPN Gateway (as fallback / redundancy)
###############################################################################

resource "azurerm_public_ip" "vpn_gateway" {
  name                = "${var.prefix}-vpn-gw-pip"
  location            = data.azurerm_resource_group.hybrid_identity.location
  resource_group_name = data.azurerm_resource_group.hybrid_identity.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = var.tags
}

resource "azurerm_virtual_network_gateway" "hybrid" {
  name                = "${var.prefix}-vnet-gateway"
  location            = data.azurerm_resource_group.hybrid_identity.location
  resource_group_name = data.azurerm_resource_group.hybrid_identity.name
  type                = "ExpressRoute"
  sku                 = "ErGw1AZ"

  ip_configuration {
    name                          = "default"
    public_ip_address_id          = azurerm_public_ip.vpn_gateway.id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.gateway.id
  }

  tags = var.tags
}

###############################################################################
# Connection: Gateway ↔ ExpressRoute Circuit
###############################################################################

resource "azurerm_virtual_network_gateway_connection" "expressroute" {
  name                       = "${var.prefix}-er-connection"
  location                   = data.azurerm_resource_group.hybrid_identity.location
  resource_group_name        = data.azurerm_resource_group.hybrid_identity.name
  type                       = "ExpressRoute"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.hybrid.id
  express_route_circuit_id   = azurerm_express_route_circuit.hybrid.id

  tags = var.tags
}

###############################################################################
# Monitoring
###############################################################################

resource "azurerm_monitor_metric_alert" "expressroute_health" {
  name                = "${var.prefix}-er-health-alert"
  resource_group_name = data.azurerm_resource_group.hybrid_identity.name
  scopes              = [azurerm_express_route_circuit.hybrid.id]
  description         = "Alert when ExpressRoute circuit health degrades"
  severity            = 1
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.Network/expressRouteCircuits"
    metric_name      = "ArpAvailability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 90
  }

  tags = var.tags
}
