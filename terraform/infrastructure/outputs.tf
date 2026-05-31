output "instance_id" {
  description = "EC2 instance ID"
  value       = module.compute.instance_id
}

output "instance_public_ip" {
  description = "EC2 instance public IP (Elastic IP)"
  value       = module.compute.instance_public_ip
}

output "instance_public_dns" {
  description = "EC2 instance public DNS"
  value       = module.compute.instance_public_dns
}

output "app_url" {
  description = "Application URL"
  value       = "http://${module.compute.instance_public_ip}"
}

output "security_group_id" {
  description = "Security group ID"
  value       = module.networking.security_group_id
}
