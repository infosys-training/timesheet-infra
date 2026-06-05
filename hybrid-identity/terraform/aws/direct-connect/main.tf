###############################################################################
# AWS Direct Connect – Private connectivity for hybrid identity traffic
#
# Provisions:
#   - Direct Connect Gateway
#   - Virtual Private Gateway attached to AD Connector VPC
#   - BGP peering configuration
#   - Route propagation to AD Connector subnets
###############################################################################

terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.30"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

###############################################################################
# Direct Connect Gateway
###############################################################################

resource "aws_dx_gateway" "hybrid" {
  name            = "${var.prefix}-dx-gateway"
  amazon_side_asn = var.amazon_side_asn
}

###############################################################################
# Virtual Private Gateway (attached to AD Connector VPC)
###############################################################################

resource "aws_vpn_gateway" "hybrid" {
  vpc_id          = var.vpc_id
  amazon_side_asn = var.amazon_side_asn

  tags = merge(var.tags, {
    Name = "${var.prefix}-vpn-gateway"
  })
}

resource "aws_vpn_gateway_route_propagation" "ad_subnets" {
  count          = length(var.route_table_ids)
  vpn_gateway_id = aws_vpn_gateway.hybrid.id
  route_table_id = var.route_table_ids[count.index]
}

###############################################################################
# Direct Connect Gateway Association
###############################################################################

resource "aws_dx_gateway_association" "hybrid" {
  dx_gateway_id         = aws_dx_gateway.hybrid.id
  associated_gateway_id = aws_vpn_gateway.hybrid.id

  allowed_prefixes = var.allowed_prefixes
}

###############################################################################
# Transit Virtual Interface (created after physical connection is provisioned)
###############################################################################

resource "aws_dx_private_virtual_interface" "hybrid" {
  count = var.dx_connection_id != "" ? 1 : 0

  connection_id    = var.dx_connection_id
  name             = "${var.prefix}-dx-vif"
  dx_gateway_id    = aws_dx_gateway.hybrid.id
  vlan             = var.vlan_id
  address_family   = "ipv4"
  bgp_asn          = var.customer_bgp_asn
  amazon_address   = var.amazon_address
  customer_address = var.customer_address
  tags = merge(var.tags, {
    Name = "${var.prefix}-dx-private-vif"
  })
}

###############################################################################
# Site-to-Site VPN (as failover for Direct Connect)
###############################################################################

resource "aws_customer_gateway" "onprem" {
  bgp_asn    = var.customer_bgp_asn
  ip_address = var.onprem_vpn_endpoint_ip
  type       = "ipsec.1"

  tags = merge(var.tags, {
    Name = "${var.prefix}-customer-gateway"
  })
}

resource "aws_vpn_connection" "failover" {
  vpn_gateway_id      = aws_vpn_gateway.hybrid.id
  customer_gateway_id = aws_customer_gateway.onprem.id
  type                = "ipsec.1"
  static_routes_only  = false

  tags = merge(var.tags, {
    Name = "${var.prefix}-vpn-failover"
  })
}

###############################################################################
# CloudWatch Monitoring
###############################################################################

resource "aws_cloudwatch_metric_alarm" "dx_connection_state" {
  count = var.dx_connection_id != "" ? 1 : 0

  alarm_name          = "${var.prefix}-dx-connection-state"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "ConnectionState"
  namespace           = "AWS/DX"
  period              = 300
  statistic           = "Minimum"
  threshold           = 1
  alarm_description   = "Direct Connect link is down"

  dimensions = {
    ConnectionId = var.dx_connection_id
  }

  alarm_actions = var.sns_alarm_topic_arns

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "vpn_tunnel_state" {
  alarm_name          = "${var.prefix}-vpn-tunnel-state"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "TunnelState"
  namespace           = "AWS/VPN"
  period              = 300
  statistic           = "Maximum"
  threshold           = 1
  alarm_description   = "VPN failover tunnel is down"

  dimensions = {
    VpnId = aws_vpn_connection.failover.id
  }

  alarm_actions = var.sns_alarm_topic_arns

  tags = var.tags
}
