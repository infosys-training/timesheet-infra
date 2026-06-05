output "workload_identity_pool_id" {
  description = "Workload Identity Pool ID"
  value       = google_iam_workload_identity_pool.onprem.workload_identity_pool_id
}

output "workload_identity_pool_name" {
  description = "Full resource name of the workload identity pool"
  value       = google_iam_workload_identity_pool.onprem.name
}

output "saml_provider_resource_name" {
  description = "Full resource name of the SAML provider"
  value       = google_iam_workload_identity_pool_provider.saml.name
}

output "oidc_provider_resource_name" {
  description = "Full resource name of the OIDC provider (if enabled)"
  value       = var.enable_oidc ? google_iam_workload_identity_pool_provider.oidc[0].name : null
}

output "workload_service_account_emails" {
  description = "Emails of service accounts created for on-prem workloads"
  value       = { for k, v in google_service_account.onprem_workload : k => v.email }
}

output "credential_config_template" {
  description = "Template for on-prem workload credential config file"
  value = jsonencode({
    type                              = "external_account"
    audience                          = "//iam.googleapis.com/${google_iam_workload_identity_pool.onprem.name}/providers/${google_iam_workload_identity_pool_provider.saml.workload_identity_pool_provider_id}"
    subject_token_type                = "urn:ietf:params:oauth:token-type:saml2"
    token_url                         = "https://sts.googleapis.com/v1/token"
    service_account_impersonation_url = ""
    credential_source = {
      file   = "/var/run/saml/assertion.xml"
      format = { type = "text" }
    }
  })
}
