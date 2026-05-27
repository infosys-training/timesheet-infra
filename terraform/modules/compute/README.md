# Compute Module

This module provisions the EC2 compute infrastructure including the instance, IAM roles/policies for ECR access and SSM Session Manager, an instance profile, and an Elastic IP for stable addressing.

## Resources Created

- **IAM Role** (`aws_iam_role`) — EC2 role with assume-role trust policy.
- **IAM Role Policy** (`aws_iam_role_policy`) — Grants ECR pull access scoped to a specific repository.
- **IAM Policy Attachment** (`aws_iam_role_policy_attachment`) — Attaches `AmazonSSMManagedInstanceCore` for Session Manager access.
- **Instance Profile** (`aws_iam_instance_profile`) — Connects the IAM role to the EC2 instance.
- **EC2 Instance** (`aws_instance`) — Amazon Linux 2023 instance with encrypted gp3 root volume and user data for application deployment.
- **Elastic IP** (`aws_eip`) — Static public IP address attached to the instance.

## Usage

```hcl
module "compute" {
  source = "../modules/compute"

  aws_region              = "us-east-1"
  environment             = "production"
  project                 = "client-timesheet-app"
  instance_type           = "t3.micro"
  instance_name           = "client-timesheet-app"
  iam_role_name           = "client-timesheet-ec2-role"
  instance_profile_name   = "client-timesheet-ec2-profile"
  security_group_id       = module.networking.security_group_id
  subnet_id               = module.networking.subnet_id
  ecr_repository_url      = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-app"
  ecr_repository_arn      = "arn:aws:ecr:us-east-1:123456789012:repository/my-app"
  app_port                = 3001
  user_data_template_path = "${path.module}/user_data.sh"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `aws_region` | AWS region for resources | `string` | `"us-east-1"` | no |
| `environment` | Environment name (e.g., production, staging) | `string` | `"production"` | no |
| `project` | Project name for resource tagging | `string` | `"client-timesheet-app"` | no |
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` | no |
| `instance_name` | Name tag for the EC2 instance | `string` | `"client-timesheet-app"` | no |
| `root_volume_size` | Size of the root EBS volume in GB | `number` | `20` | no |
| `iam_role_name` | Name for the EC2 IAM role | `string` | `"client-timesheet-ec2-role"` | no |
| `instance_profile_name` | Name for the EC2 instance profile | `string` | `"client-timesheet-ec2-profile"` | no |
| `security_group_id` | Security group ID to attach to the EC2 instance | `string` | — | yes |
| `subnet_id` | Subnet ID where the EC2 instance will be launched | `string` | — | yes |
| `ecr_repository_url` | ECR repository URL for the application | `string` | — | yes |
| `ecr_repository_arn` | ECR repository ARN for IAM policy scoping | `string` | — | yes |
| `app_port` | Application port | `number` | `3001` | no |
| `user_data_template_path` | Path to the user_data.sh template file | `string` | — | yes |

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
