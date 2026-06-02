output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.this.id
}

output "instance_public_ip" {
  description = "EC2 instance public IP (Elastic IP)"
  value       = aws_eip.this.public_ip
}

output "instance_public_dns" {
  description = "EC2 instance public DNS"
  value       = aws_eip.this.public_dns
}

output "app_url" {
  description = "Application URL via Elastic IP"
  value       = "http://${aws_eip.this.public_ip}"
}

output "iam_role_arn" {
  description = "ARN of the EC2 IAM role"
  value       = aws_iam_role.this.arn
}

output "iam_role_name" {
  description = "Name of the EC2 IAM role"
  value       = aws_iam_role.this.name
}

output "instance_profile_name" {
  description = "Name of the IAM instance profile"
  value       = aws_iam_instance_profile.this.name
}
