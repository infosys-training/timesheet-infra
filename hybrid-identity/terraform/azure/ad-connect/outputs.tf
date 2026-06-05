output "resource_group_name" {
  description = "Name of the hybrid identity resource group"
  value       = azurerm_resource_group.hybrid_identity.name
}

output "vnet_id" {
  description = "VNet ID for peering with ExpressRoute/VPN gateway"
  value       = azurerm_virtual_network.ad_connect.id
}

output "subnet_id" {
  description = "Subnet ID where AD Connect server resides"
  value       = azurerm_subnet.ad_connect.id
}

output "ad_connect_vm_id" {
  description = "AD Connect VM resource ID"
  value       = azurerm_windows_virtual_machine.ad_connect.id
}

output "ad_connect_private_ip" {
  description = "Private IP of the AD Connect server"
  value       = azurerm_network_interface.ad_connect.private_ip_address
}

output "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID for hybrid identity monitoring"
  value       = azurerm_log_analytics_workspace.hybrid_identity.id
}

output "cloud_sync_app_id" {
  description = "Application ID of the Cloud Sync service principal"
  value       = azuread_application.cloud_sync.client_id
}
