# Compute Module

This module manages the compute resources for the Client Timesheet application, including the EC2 instance, IAM roles and policies, and an Elastic IP address.

## Resources Created

- **EC2 Instance** - Amazon Linux 2023 instance with encrypted gp3 root volume
- **Elastic IP** - Static public IP address attached to the instance
- **IAM Role** - EC2 role with ECR pull and SSM Session Manager permissions
- **IAM Instance Profile** - Profile linking the role to the EC2 instance
- **IAM Role Policy** - ECR access policy for pulling container images
- **SSM Policy Attachment** - Enables Session Manager access (no SSH needed)

## Usage

```hcl
module "compute" {
  source = "../modules/compute"

  aws_region          = "us-east-1"
  environment         = "production"
  project             = "client-timesheet-app"
  instance_type       = "t3.micro"
  subnet_id           = module.networking.subnet_id
  security_group_id   = module.networking.security_group_id
  ecr_repository_url  = var.ecr_repository_url
  ecr_repository_arn  = var.ecr_repository_arn
  app_port            = 3001
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| aws_region | AWS region for resources | `string` | `"us-east-1"` | no |
| environment | Environment name (e.g., production, staging) | `string` | `"production"` | no |
| project | Project name for resource tagging | `string` | `"client-timesheet-app"` | no |
| instance_type | EC2 instance type | `string` | `"t3.micro"` | no |
| root_volume_size | Root EBS volume size in GB | `number` | `20` | no |
| subnet_id | Subnet ID to launch the instance in | `string` | - | yes |
| security_group_id | Security group ID to attach to the instance | `string` | - | yes |
| ecr_repository_url | ECR repository URL for the application | `string` | - | yes |
| ecr_repository_arn | ECR repository ARN for IAM policy scoping | `string` | - | yes |
| app_port | Application port | `number` | `3001` | no |
| iam_role_name | Name of the IAM role for EC2 | `string` | `"client-timesheet-ec2-role"` | no |
| instance_profile_name | Name of the IAM instance profile | `string` | `"client-timesheet-ec2-profile"` | no |

## Outputs

| Name | Description |
|------|-------------|
| instance_id | EC2 instance ID |
| instance_public_ip | EC2 instance public IP (Elastic IP) |
| instance_public_dns | EC2 instance public DNS |
| app_url | Application URL |
| iam_role_name | Name of the EC2 IAM role |
| iam_role_arn | ARN of the EC2 IAM role |
