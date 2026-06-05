output "vpc_id" {
  description = "ID of the default VPC"
  value       = aws_default_vpc.default.id
}

output "subnet_id" {
  description = "ID of the default subnet"
  value       = aws_default_subnet.default.id
}

output "security_group_id" {
  description = "ID of the application security group"
  value       = aws_security_group.app.id
}

output "availability_zones" {
  description = "List of available availability zones"
  value       = data.aws_availability_zones.available.names
}
