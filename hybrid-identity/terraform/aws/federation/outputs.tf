output "saml_provider_arn" {
  description = "ARN of the SAML identity provider"
  value       = aws_iam_saml_provider.onprem.arn
}

output "oidc_provider_arn" {
  description = "ARN of the OIDC identity provider"
  value       = var.enable_oidc ? aws_iam_openid_connect_provider.onprem[0].arn : null
}

output "admin_role_arn" {
  description = "ARN of the federated admin role"
  value       = aws_iam_role.federated_admin.arn
}

output "readonly_role_arn" {
  description = "ARN of the federated read-only role"
  value       = aws_iam_role.federated_readonly.arn
}

output "developer_role_arn" {
  description = "ARN of the federated developer role"
  value       = aws_iam_role.federated_developer.arn
}

output "saml_login_url" {
  description = "AWS SAML SSO login URL"
  value       = "https://signin.aws.amazon.com/saml"
}
