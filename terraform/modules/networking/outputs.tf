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

output "availability_zone" {
  description = "Availability zone of the default subnet"
  value       = aws_default_subnet.default.availability_zone
}
