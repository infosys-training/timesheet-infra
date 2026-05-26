# Compute Module

Manages the EC2 instance, IAM roles, instance profile, and Elastic IP for the Client Timesheet application. Uses SSM Session Manager for secure access (no SSH keys required).

## Resources Created

| Resource | Description |
|----------|-------------|
| `aws_instance` | EC2 instance running the application container |
| `aws_eip` | Elastic IP for a consistent public address |
| `aws_iam_role` | IAM role for the EC2 instance (ECR pull + SSM access) |
| `aws_iam_role_policy` | ECR pull policy scoped to the application repository |
| `aws_iam_role_policy_attachment` | SSM Managed Instance Core policy |
| `aws_iam_instance_profile` | Instance profile linking the IAM role to the EC2 instance |

## Usage

```hcl
module "compute" {
  source = "../modules/compute"

  instance_type      = "t3.micro"
  subnet_id          = module.networking.subnet_id
  security_group_ids = [module.networking.security_group_id]
  ecr_repository_arn = var.ecr_repository_arn
  environment        = "production"

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region     = var.aws_region
    ecr_repository = var.ecr_repository_url
    app_port       = var.app_port
  }))
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` | no |
| `subnet_id` | Subnet ID where the EC2 instance will be launched | `string` | - | yes |
| `security_group_ids` | List of security group IDs to attach to the EC2 instance | `list(string)` | - | yes |
| `ecr_repository_arn` | ECR repository ARN for IAM policy scoping | `string` | - | yes |
| `user_data` | Base64-encoded user data script for EC2 initialization | `string` | `null` | no |
| `environment` | Environment name (e.g. production, staging) | `string` | `"production"` | no |
| `project_name` | Project name for resource tagging | `string` | `"client-timesheet-app"` | no |
| `instance_name` | Name tag for the EC2 instance | `string` | `"client-timesheet-app"` | no |
| `iam_role_name` | Name for the EC2 IAM role | `string` | `"client-timesheet-ec2-role"` | no |
| `instance_profile_name` | Name for the EC2 instance profile | `string` | `"client-timesheet-ec2-profile"` | no |
| `root_volume_size` | Size of the root EBS volume in GB | `number` | `20` | no |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | EC2 instance public IP (Elastic IP) |
| `instance_public_dns` | EC2 instance public DNS |
| `app_url` | Application URL |
| `iam_role_name` | Name of the EC2 IAM role |
| `iam_role_arn` | ARN of the EC2 IAM role |
| `instance_profile_name` | Name of the EC2 instance profile |
