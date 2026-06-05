###############################################################################
# Azure AD – SAML/OIDC Federation with On-Prem IdP
#
# Configures Azure AD as a relying party for an on-prem SAML/OIDC IdP:
#   - Enterprise Application (SAML SP registration)
#   - Claims mapping policies
#   - Custom domain verification
#   - External Identities / B2B federation
#
# Pattern: FEDERATION – On-prem IdP issues tokens trusted by Azure apps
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

provider "azuread" {
  tenant_id = var.tenant_id
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

###############################################################################
# SAML Enterprise Application (SP)
###############################################################################

resource "azuread_application" "saml_sp" {
  display_name = "${var.prefix}-onprem-federation"

  identifier_uris = [var.saml_entity_id]

  web {
    redirect_uris = var.saml_reply_urls
    homepage_url  = var.app_homepage_url

    implicit_grant {
      id_token_issuance_enabled = true
    }
  }

  group_membership_claims = ["SecurityGroup"]

  optional_claims {
    saml2_token {
      name                  = "groups"
      essential             = true
      additional_properties = ["sam_account_name"]
    }
    saml2_token {
      name      = "upn"
      essential = true
    }
    saml2_token {
      name = "email"
    }
  }

  required_resource_access {
    resource_app_id = "00000003-0000-0000-c000-000000000000" # Microsoft Graph

    resource_access {
      id   = "e1fe6dd8-ba31-4d61-89e7-88639da4683d" # User.Read
      type = "Scope"
    }
  }

  tags = ["HybridIdentity", "SAML", "Federation"]
}

resource "azuread_service_principal" "saml_sp" {
  client_id                     = azuread_application.saml_sp.client_id
  app_role_assignment_required  = var.require_assignment
  preferred_single_sign_on_mode = "saml"

  saml_single_sign_on {
    relay_state = var.saml_relay_state
  }

  feature_tags {
    enterprise            = true
    custom_single_sign_on = true
  }
}

###############################################################################
# SAML Signing Certificate
###############################################################################

resource "azuread_service_principal_token_signing_certificate" "saml" {
  service_principal_id = azuread_service_principal.saml_sp.id
  display_name         = "CN=${var.prefix}-saml-signing"
  end_date             = var.certificate_end_date
}

###############################################################################
# Claims Mapping Policy – Map on-prem AD attributes
###############################################################################

resource "azuread_claims_mapping_policy" "onprem_claims" {
  display_name = "${var.prefix}-onprem-claims-mapping"

  definition = [jsonencode({
    ClaimsMappingPolicy = {
      Version              = 1
      IncludeBasicClaimSet = "true"
      ClaimsSchema = [
        {
          Source        = "user"
          ID            = "userprincipalname"
          SamlClaimType = "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier"
        },
        {
          Source        = "user"
          ID            = "givenname"
          SamlClaimType = "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/givenname"
        },
        {
          Source        = "user"
          ID            = "surname"
          SamlClaimType = "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/surname"
        },
        {
          Source        = "user"
          ID            = "mail"
          SamlClaimType = "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress"
        },
        {
          Source        = "user"
          ID            = "onpremisessamaccountname"
          SamlClaimType = "http://schemas.microsoft.com/ws/2008/06/identity/claims/windowsaccountname"
        },
        {
          Source        = "user"
          ID            = "department"
          SamlClaimType = "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/department"
        }
      ]
    }
  })]
}

###############################################################################
# B2B / External Identities – Direct Federation with on-prem IdP
###############################################################################

resource "azuread_custom_directory_role" "federation_admin" {
  display_name = "${var.prefix}-federation-admin"
  description  = "Can manage external identity federation settings"
  enabled      = true
  version      = "1.0"

  permissions {
    allowed_resource_actions = [
      "microsoft.directory/domains/federation/update",
      "microsoft.directory/identityProviders/allProperties/allTasks",
    ]
  }
}

###############################################################################
# Diagnostic Settings – Audit federation events
###############################################################################

resource "azurerm_resource_group" "federation" {
  name     = "${var.prefix}-federation-rg"
  location = var.location
}

resource "azurerm_log_analytics_workspace" "federation" {
  name                = "${var.prefix}-federation-law"
  location            = azurerm_resource_group.federation.location
  resource_group_name = azurerm_resource_group.federation.name
  sku                 = "PerGB2018"
  retention_in_days   = 90
}
