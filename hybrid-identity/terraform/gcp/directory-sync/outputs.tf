output "workforce_pool_id" {
  description = "Workforce identity pool ID"
  value       = google_iam_workforce_pool.onprem.workforce_pool_id
}

output "workforce_pool_name" {
  description = "Workforce identity pool full resource name"
  value       = google_iam_workforce_pool.onprem.name
}

output "saml_provider_id" {
  description = "SAML workforce identity provider ID"
  value       = google_iam_workforce_pool_provider.saml.provider_id
}

output "gcds_service_account_email" {
  description = "GCDS sync service account email"
  value       = google_service_account.gcds.email
}

output "vpc_id" {
  description = "VPC for identity sync traffic"
  value       = google_compute_network.identity_sync.id
}

output "subnet_id" {
  description = "Subnet for identity sync"
  value       = google_compute_subnetwork.identity_sync.id
}
