output "directory_id" {
  description = "AWS Directory Service AD Connector ID"
  value       = aws_directory_service_directory.ad_connector.id
}

output "directory_dns_ips" {
  description = "DNS IP addresses of the AD Connector"
  value       = aws_directory_service_directory.ad_connector.dns_ip_addresses
}

output "vpc_id" {
  description = "VPC ID hosting the AD Connector"
  value       = aws_vpc.ad_connector.id
}

output "subnet_ids" {
  description = "Subnet IDs used by the AD Connector"
  value       = aws_subnet.ad_connector[*].id
}

output "security_group_id" {
  description = "Security group ID for AD Connector traffic"
  value       = aws_security_group.ad_connector.id
}
