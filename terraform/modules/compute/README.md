# Compute Module

Provisions an EC2 instance with IAM role, instance profile, EIP, and user data for running a Dockerized application with ECR access and SSM Session Manager.

## Input Variables

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `aws_region` | `string` | — | AWS region for resources |
| `environment` | `string` | — | Environment name |
| `project_name` | `string` | `"client-timesheet-app"` | Project name used for resource naming |
| `instance_type` | `string` | `"t3.micro"` | EC2 instance type |
| `subnet_id` | `string` | — | Subnet ID to launch the instance in |
| `security_group_ids` | `list(string)` | — | List of security group IDs to attach |
| `ecr_repository_url` | `string` | — | ECR repository URL for pulling images |
| `ecr_repository_arn` | `string` | — | ECR repository ARN for IAM policy scoping |
| `app_port` | `number` | `3001` | Application port |
| `root_volume_size` | `number` | `20` | Root EBS volume size in GB |
| `tags` | `map(string)` | `{}` | Additional tags to apply to resources |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | EC2 instance public IP (Elastic IP) |
| `instance_public_dns` | EC2 instance public DNS |
| `app_url` | Application URL |
| `iam_role_name` | IAM role name for the EC2 instance |
| `iam_role_arn` | IAM role ARN for the EC2 instance |

## Usage Example

```hcl
module "compute" {
  source              = "../modules/compute"
  aws_region          = "us-east-1"
  environment         = "production"
  instance_type       = "t3.micro"
  subnet_id           = module.networking.subnet_id
  security_group_ids  = [module.networking.security_group_id]
  ecr_repository_url  = module.container_registry.repository_url
  ecr_repository_arn  = module.container_registry.repository_arn
}
```
