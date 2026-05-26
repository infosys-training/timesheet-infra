output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.app.id
}

output "eip_public_ip" {
  description = "Public IP address of the Elastic IP"
  value       = aws_eip.app.public_ip
}

output "eip_public_dns" {
  description = "Public DNS of the Elastic IP"
  value       = aws_eip.app.public_dns
}

output "iam_role_name" {
  description = "Name of the EC2 IAM role"
  value       = aws_iam_role.ec2_role.name
}

output "iam_role_arn" {
  description = "ARN of the EC2 IAM role"
  value       = aws_iam_role.ec2_role.arn
}

output "instance_profile_name" {
  description = "Name of the EC2 instance profile"
  value       = aws_iam_instance_profile.ec2_profile.name
}
