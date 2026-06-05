output "token_exchange_function_arn" {
  description = "ARN of the token exchange Lambda function"
  value       = aws_lambda_function.token_exchange.arn
}

output "token_exchange_invoke_arn" {
  description = "Invoke ARN of the token exchange Lambda"
  value       = aws_lambda_function.token_exchange.invoke_arn
}

output "token_cache_table_name" {
  description = "DynamoDB table name for token cache"
  value       = aws_dynamodb_table.token_cache.name
}

output "dashboard_url" {
  description = "CloudWatch dashboard URL"
  value       = "https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${aws_cloudwatch_dashboard.token_bridge.dashboard_name}"
}
