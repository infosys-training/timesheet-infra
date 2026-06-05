###############################################################################
# GCP – Workload Identity Federation with On-Prem IdP
#
# For service-to-service token exchange (workloads, not humans).
# Human federation is handled in ../directory-sync via Workforce Identity.
#
# This config:
#   - Creates a Workload Identity Pool + SAML/OIDC providers
#   - Maps on-prem service identity attributes to GCP IAM
#   - Enables on-prem workloads to call GCP APIs without service account keys
#
# Pattern: TOKEN BRIDGE – On-prem SAML/OIDC → GCP OAuth2 access token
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
# Workload Identity Pool
###############################################################################

resource "google_iam_workload_identity_pool" "onprem" {
  workload_identity_pool_id = "${var.prefix}-onprem-workloads"
  display_name              = "On-Premises Workloads"
  description               = "Identity pool for on-prem services to access GCP via token exchange"
  disabled                  = false
}

###############################################################################
# SAML Provider – On-prem AD FS for workload identity
###############################################################################

resource "google_iam_workload_identity_pool_provider" "saml" {
  workload_identity_pool_id          = google_iam_workload_identity_pool.onprem.workload_identity_pool_id
  workload_identity_pool_provider_id = "${var.prefix}-adfs-saml"
  display_name                       = "On-Prem AD FS (SAML)"
  description                        = "SAML-based workload identity from on-prem AD FS"
  disabled                           = false
  attribute_condition                = var.attribute_condition

  attribute_mapping = {
    "google.subject"         = "assertion.subject"
    "attribute.service_name" = "assertion.attributes.servicename[0]"
    "attribute.environment"  = "assertion.attributes.environment[0]"
    "attribute.department"   = "assertion.attributes.department[0]"
  }

  saml {
    idp_metadata_xml = var.saml_idp_metadata_xml
  }
}

###############################################################################
# OIDC Provider – On-prem IdP for workload identity
###############################################################################

resource "google_iam_workload_identity_pool_provider" "oidc" {
  count = var.enable_oidc ? 1 : 0

  workload_identity_pool_id          = google_iam_workload_identity_pool.onprem.workload_identity_pool_id
  workload_identity_pool_provider_id = "${var.prefix}-onprem-oidc"
  display_name                       = "On-Prem OIDC Provider"
  description                        = "OIDC-based workload identity from on-prem"
  disabled                           = false
  attribute_condition                = var.attribute_condition

  attribute_mapping = {
    "google.subject"         = "assertion.sub"
    "attribute.service_name" = "assertion.service_name"
    "attribute.environment"  = "assertion.environment"
  }

  oidc {
    issuer_uri        = var.oidc_issuer_uri
    allowed_audiences = var.oidc_audiences
  }
}

###############################################################################
# Service Account impersonation for on-prem workloads
###############################################################################

resource "google_service_account" "onprem_workload" {
  for_each = var.workload_service_accounts

  account_id   = each.key
  display_name = each.value.display_name
  description  = "Impersonated by on-prem workload: ${each.value.display_name}"
}

resource "google_service_account_iam_member" "workload_identity_binding" {
  for_each = var.workload_service_accounts

  service_account_id = google_service_account.onprem_workload[each.key].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.onprem.name}/attribute.service_name/${each.value.onprem_service_name}"
}

resource "google_project_iam_member" "workload_roles" {
  for_each = { for binding in local.role_bindings : "${binding.sa_key}-${binding.role}" => binding }

  project = var.project_id
  role    = each.value.role
  member  = "serviceAccount:${google_service_account.onprem_workload[each.value.sa_key].email}"
}

locals {
  role_bindings = flatten([
    for sa_key, sa_config in var.workload_service_accounts : [
      for role in sa_config.roles : {
        sa_key = sa_key
        role   = role
      }
    ]
  ])
}
