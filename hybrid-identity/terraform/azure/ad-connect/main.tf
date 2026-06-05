###############################################################################
# Azure AD Connect – Hybrid Identity Configuration
#
# Provisions the Azure-side resources for AD Connect sync:
#   - Azure AD tenant configuration
#   - Azure AD Connect Health monitoring
#   - Conditional Access policies for hybrid-joined devices
#   - Password Hash Sync (PHS) or Pass-Through Auth (PTA) readiness
#
# Prerequisites:
#   - On-prem AD DS domain controller reachable via ExpressRoute/VPN
#   - Azure AD Connect agent installed on an on-prem Windows Server
#   - Global Administrator credentials for initial setup
###############################################################################

terraform {
  required_version = ">= 1.5"
  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.47"
    }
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

provider "azuread" {
  tenant_id = var.tenant_id
}

###############################################################################
# Data Sources
###############################################################################

data "azuread_client_config" "current" {}

data "azurerm_subscription" "current" {}

###############################################################################
# Resource Group
###############################################################################

resource "azurerm_resource_group" "hybrid_identity" {
  name     = "${var.prefix}-hybrid-identity-rg"
  location = var.location

  tags = var.tags
}

###############################################################################
# Virtual Network for AD Connect Server
###############################################################################

resource "azurerm_virtual_network" "ad_connect" {
  name                = "${var.prefix}-adconnect-vnet"
  address_space       = [var.vnet_address_space]
  location            = azurerm_resource_group.hybrid_identity.location
  resource_group_name = azurerm_resource_group.hybrid_identity.name

  tags = var.tags
}

resource "azurerm_subnet" "ad_connect" {
  name                 = "adconnect-subnet"
  resource_group_name  = azurerm_resource_group.hybrid_identity.name
  virtual_network_name = azurerm_virtual_network.ad_connect.name
  address_prefixes     = [var.subnet_address_prefix]
}

resource "azurerm_network_security_group" "ad_connect" {
  name                = "${var.prefix}-adconnect-nsg"
  location            = azurerm_resource_group.hybrid_identity.location
  resource_group_name = azurerm_resource_group.hybrid_identity.name

  # Allow outbound HTTPS to Azure AD
  security_rule {
    name                       = "AllowAzureADOutbound"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = var.subnet_address_prefix
    destination_address_prefix = "AzureActiveDirectory"
  }

  # Allow outbound to Azure AD Connect Health
  security_rule {
    name                       = "AllowADConnectHealthOutbound"
    priority                   = 110
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = var.subnet_address_prefix
    destination_address_prefix = "AzureActiveDirectoryDomainServices"
  }

  # Allow inbound from on-prem AD DS (LDAP, Kerberos, DNS)
  security_rule {
    name                       = "AllowOnPremADInbound"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_ranges    = ["389", "636", "88", "53", "445", "135", "3268", "3269"]
    source_address_prefix      = var.onprem_cidr
    destination_address_prefix = var.subnet_address_prefix
  }

  tags = var.tags
}

resource "azurerm_subnet_network_security_group_association" "ad_connect" {
  subnet_id                 = azurerm_subnet.ad_connect.id
  network_security_group_id = azurerm_network_security_group.ad_connect.id
}

###############################################################################
# Azure AD Connect Server (Windows VM)
###############################################################################

resource "azurerm_network_interface" "ad_connect" {
  name                = "${var.prefix}-adconnect-nic"
  location            = azurerm_resource_group.hybrid_identity.location
  resource_group_name = azurerm_resource_group.hybrid_identity.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.ad_connect.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = var.tags
}

resource "azurerm_windows_virtual_machine" "ad_connect" {
  name                  = "${var.prefix}-adconnect"
  resource_group_name   = azurerm_resource_group.hybrid_identity.name
  location              = azurerm_resource_group.hybrid_identity.location
  size                  = var.vm_size
  admin_username        = var.admin_username
  admin_password        = var.admin_password
  network_interface_ids = [azurerm_network_interface.ad_connect.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
    disk_size_gb         = 128
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-g2"
    version   = "latest"
  }

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

###############################################################################
# Azure AD Connect Health – Log Analytics
###############################################################################

resource "azurerm_log_analytics_workspace" "hybrid_identity" {
  name                = "${var.prefix}-hybrid-id-law"
  location            = azurerm_resource_group.hybrid_identity.location
  resource_group_name = azurerm_resource_group.hybrid_identity.name
  sku                 = "PerGB2018"
  retention_in_days   = 90

  tags = var.tags
}

resource "azurerm_monitor_diagnostic_setting" "aad_diagnostics" {
  name                       = "aad-diagnostics"
  target_resource_id         = "${data.azurerm_subscription.current.id}/providers/Microsoft.aadiam/diagnosticSettings/aad-diagnostics"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.hybrid_identity.id

  enabled_log {
    category = "SignInLogs"
  }

  enabled_log {
    category = "AuditLogs"
  }

  enabled_log {
    category = "NonInteractiveUserSignInLogs"
  }

  enabled_log {
    category = "ServicePrincipalSignInLogs"
  }
}

###############################################################################
# Conditional Access – Require Hybrid Azure AD Join
###############################################################################

resource "azuread_conditional_access_policy" "require_hybrid_join" {
  display_name = "Require Hybrid Azure AD Joined Device"
  state        = var.conditional_access_state

  conditions {
    client_app_types = ["browser", "mobileAppsAndDesktopClients"]

    applications {
      included_applications = ["All"]
      excluded_applications = var.excluded_app_ids
    }

    users {
      included_groups = var.conditional_access_groups
    }

    locations {
      included_locations = ["All"]
      excluded_locations = [azuread_named_location.corporate_network.id]
    }
  }

  grant_controls {
    operator                      = "OR"
    built_in_controls             = ["domainJoinedDevice"]
    terms_of_use                  = []
    custom_authentication_factors = []
  }
}

resource "azuread_named_location" "corporate_network" {
  display_name = "Corporate Network"

  ip {
    ip_ranges = var.corporate_ip_ranges
    trusted   = true
  }
}

###############################################################################
# Service Principal for AD Connect Cloud Sync (alternative to AD Connect)
###############################################################################

resource "azuread_application" "cloud_sync" {
  display_name = "${var.prefix}-cloud-sync-app"

  required_resource_access {
    resource_app_id = "00000003-0000-0000-c000-000000000000" # Microsoft Graph

    resource_access {
      id   = "7ab1d382-f21e-4acd-a863-ba3e13f7da61" # Directory.Read.All
      type = "Role"
    }

    resource_access {
      id   = "19dbc75e-c2e2-444c-a770-ec596d83d060" # Directory.ReadWrite.All
      type = "Role"
    }
  }

  web {
    redirect_uris = ["https://login.microsoftonline.com/common/oauth2/nativeclient"]
  }
}

resource "azuread_service_principal" "cloud_sync" {
  client_id = azuread_application.cloud_sync.client_id
}
