output "saml_app_id" {
  description = "SAML application (client) ID"
  value       = azuread_application.saml_sp.client_id
}

output "saml_sp_object_id" {
  description = "SAML service principal object ID"
  value       = azuread_service_principal.saml_sp.object_id
}

output "saml_metadata_url" {
  description = "URL to download the Azure AD SAML federation metadata"
  value       = "https://login.microsoftonline.com/${var.tenant_id}/federationmetadata/2007-06/federationmetadata.xml?appid=${azuread_application.saml_sp.client_id}"
}

output "saml_login_url" {
  description = "SAML SSO login URL"
  value       = "https://login.microsoftonline.com/${var.tenant_id}/saml2"
}

output "saml_signing_certificate_thumbprint" {
  description = "Thumbprint of the SAML signing certificate"
  value       = azuread_service_principal_token_signing_certificate.saml.thumbprint
}
