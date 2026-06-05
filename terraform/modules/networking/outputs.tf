output "vpc_id" {
  description = "ID of the default VPC"
  value       = aws_default_vpc.this.id
}

output "subnet_id" {
  description = "ID of the default subnet"
  value       = aws_default_subnet.this.id
}

output "security_group_id" {
  description = "ID of the security group"
  value       = aws_security_group.this.id
}

output "availability_zone" {
  description = "Availability zone of the default subnet"
  value       = aws_default_subnet.this.availability_zone
}
