###############################################################################
# Google Cloud Directory Sync – Cloud Identity / Workspace
#
# Configures GCP-side resources for syncing on-prem AD identities:
#   - Cloud Identity group/user provisioning via GCDS
#   - Workforce Identity Federation for on-prem SAML/OIDC
#   - Organization policy constraints for identity governance
#
# Note: GCDS itself is an on-prem Java agent; this config provisions the
# GCP-side trust relationships and IAM bindings that GCDS syncs into.
#
# Prerequisites:
#   - GCDS agent installed on-prem and configured with AD OU mappings
#   - Cloud Identity or Google Workspace super-admin credentials
#   - VPN/Interconnect for agent-to-GCP communication
###############################################################################

terraform {
  required_version = ">= 1.5"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.10"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 5.10"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

provider "google-beta" {
  project = var.project_id
  region  = var.region
}

###############################################################################
# Data Sources
###############################################################################

data "google_organization" "org" {
  count        = var.organization_id != "" ? 1 : 0
  organization = var.organization_id
}

data "google_project" "current" {}

###############################################################################
# Enable required APIs
###############################################################################

resource "google_project_service" "required_apis" {
  for_each = toset([
    "iam.googleapis.com",
    "cloudidentity.googleapis.com",
    "sts.googleapis.com",
    "iamcredentials.googleapis.com",
    "admin.googleapis.com",
    "groupssettings.googleapis.com",
  ])

  service            = each.value
  disable_on_destroy = false
}

###############################################################################
# Workforce Identity Pool – Federate with on-prem SAML IdP
###############################################################################

resource "google_iam_workforce_pool" "onprem" {
  provider          = google-beta
  workforce_pool_id = "${var.prefix}-onprem-pool"
  parent            = "organizations/${var.organization_id}"
  location          = "global"
  display_name      = "On-Premises AD Federation Pool"
  description       = "Workforce identity pool for on-prem AD users via SAML federation"

  session_duration = "${var.session_duration_seconds}s"
}

resource "google_iam_workforce_pool_provider" "saml" {
  provider            = google-beta
  workforce_pool_id   = google_iam_workforce_pool.onprem.workforce_pool_id
  location            = google_iam_workforce_pool.onprem.location
  provider_id         = "${var.prefix}-adfs-saml"
  display_name        = "On-Prem AD FS (SAML)"
  description         = "SAML federation with on-premises AD FS"
  attribute_condition = var.attribute_condition
  disabled            = false

  attribute_mapping = {
    "google.subject"       = "assertion.subject"
    "google.display_name"  = "assertion.attributes.displayname[0]"
    "google.groups"        = "assertion.attributes.groups"
    "attribute.department" = "assertion.attributes.department[0]"
    "attribute.title"      = "assertion.attributes.title[0]"
  }

  saml {
    idp_metadata_xml = var.saml_idp_metadata_xml
  }
}

###############################################################################
# Workforce Identity Pool – OIDC provider (alternative to SAML)
###############################################################################

resource "google_iam_workforce_pool_provider" "oidc" {
  provider            = google-beta
  workforce_pool_id   = google_iam_workforce_pool.onprem.workforce_pool_id
  location            = google_iam_workforce_pool.onprem.location
  provider_id         = "${var.prefix}-onprem-oidc"
  display_name        = "On-Prem OIDC Provider"
  description         = "OIDC federation with on-premises identity provider"
  attribute_condition = var.attribute_condition
  disabled            = !var.enable_oidc_provider

  attribute_mapping = {
    "google.subject"      = "assertion.sub"
    "google.display_name" = "assertion.name"
    "google.groups"       = "assertion.groups"
  }

  oidc {
    issuer_uri = var.oidc_issuer_uri
    client_id  = var.oidc_client_id

    web_sso_config {
      response_type             = "CODE"
      assertion_claims_behavior = "MERGE_USER_INFO_OVER_ID_TOKEN_CLAIMS"
    }
  }
}

###############################################################################
# Service Account for GCDS sync operations
###############################################################################

resource "google_service_account" "gcds" {
  account_id   = "${var.prefix}-gcds-sync"
  display_name = "GCDS Directory Sync Service Account"
  description  = "Used by the on-prem GCDS agent to provision users/groups"
}

resource "google_project_iam_member" "gcds_roles" {
  for_each = toset([
    "roles/iam.serviceAccountTokenCreator",
  ])

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.gcds.email}"
}

resource "google_service_account_key" "gcds" {
  count              = var.create_gcds_key ? 1 : 0
  service_account_id = google_service_account.gcds.name
}

###############################################################################
# Organization Policy – Domain Restricted Sharing
###############################################################################

resource "google_org_policy_policy" "domain_restricted" {
  count  = var.organization_id != "" ? 1 : 0
  name   = "organizations/${var.organization_id}/policies/iam.allowedPolicyMemberDomains"
  parent = "organizations/${var.organization_id}"

  spec {
    rules {
      values {
        allowed_values = var.allowed_domains
      }
    }
  }
}

###############################################################################
# IAM Bindings for Workforce Pool Users
###############################################################################

resource "google_project_iam_member" "workforce_viewer" {
  for_each = toset(var.workforce_viewer_roles)

  project = var.project_id
  role    = each.value
  member  = "principalSet://iam.googleapis.com/${google_iam_workforce_pool.onprem.name}/*"
}

###############################################################################
# VPC for private connectivity (GCDS agent → GCP APIs)
###############################################################################

resource "google_compute_network" "identity_sync" {
  name                    = "${var.prefix}-identity-sync-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "identity_sync" {
  name          = "${var.prefix}-identity-sync-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.identity_sync.id

  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
  }
}

resource "google_compute_firewall" "allow_gcds" {
  name    = "${var.prefix}-allow-gcds-outbound"
  network = google_compute_network.identity_sync.name

  allow {
    protocol = "tcp"
    ports    = ["443", "636", "389"]
  }

  direction          = "EGRESS"
  destination_ranges = ["0.0.0.0/0"]
  target_tags        = ["gcds-agent"]
}
