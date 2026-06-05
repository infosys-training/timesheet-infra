output "api_endpoint" {
  description = "API Gateway endpoint URL"
  value       = aws_apigatewayv2_api.token_bridge.api_endpoint
}

output "api_id" {
  description = "API Gateway ID"
  value       = aws_apigatewayv2_api.token_bridge.id
}

output "stage_invoke_url" {
  description = "Stage invoke URL"
  value       = aws_apigatewayv2_stage.default.invoke_url
}

output "saml_authorizer_id" {
  description = "SAML Lambda authorizer ID"
  value       = aws_apigatewayv2_authorizer.saml.id
}

output "jwt_authorizer_id" {
  description = "JWT authorizer ID"
  value       = aws_apigatewayv2_authorizer.jwt.id
}
