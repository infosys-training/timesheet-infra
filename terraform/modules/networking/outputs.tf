output "vpc_id" {
  description = "ID of the default VPC"
  value       = aws_default_vpc.default.id
}

output "subnet_id" {
  description = "ID of the default subnet"
  value       = aws_default_subnet.default.id
}

output "security_group_id" {
  description = "ID of the security group"
  value       = aws_security_group.this.id
}
