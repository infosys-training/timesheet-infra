# Compute Module

Provisions the EC2 compute infrastructure for the Client Timesheet application, including the instance, Elastic IP, IAM role with ECR pull and SSM Session Manager permissions, and an instance profile.

## Resources Created

- **EC2 Instance** (`aws_instance`) - Amazon Linux 2023 instance with encrypted gp3 root volume and user data for Docker setup.
- **Elastic IP** (`aws_eip`) - Static public IP associated with the EC2 instance.
- **IAM Role** (`aws_iam_role`) - EC2 role with assume-role policy for the EC2 service.
- **IAM Role Policy** (`aws_iam_role_policy`) - Grants ECR pull permissions scoped to the specified repository.
- **IAM Policy Attachment** (`aws_iam_role_policy_attachment`) - Attaches the SSM Managed Instance Core policy for Session Manager access.
- **Instance Profile** (`aws_iam_instance_profile`) - Links the IAM role to the EC2 instance.

## Usage

```hcl
module "compute" {
  source = "../modules/compute"

  instance_type          = "t3.micro"
  vpc_security_group_ids = [module.networking.security_group_id]
  subnet_id              = module.networking.subnet_id
  ecr_repository_arn     = var.ecr_repository_arn
  ecr_repository_url     = var.ecr_repository_url
  aws_region             = var.aws_region
  app_port               = 3001
  environment            = "production"
  project                = "client-timesheet-app"
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` |
| `vpc_security_group_ids` | List of security group IDs for the EC2 instance | `list(string)` | n/a |
| `subnet_id` | Subnet ID for the EC2 instance | `string` | n/a |
| `ecr_repository_arn` | ECR repository ARN for IAM policy scoping | `string` | n/a |
| `ecr_repository_url` | ECR repository URL for the application | `string` | n/a |
| `aws_region` | AWS region for resources | `string` | `"us-east-1"` |
| `app_port` | Application port | `number` | `3001` |
| `environment` | Environment name | `string` | `"production"` |
| `project` | Project name for resource tagging | `string` | `"client-timesheet-app"` |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | EC2 instance public IP (Elastic IP) |
| `instance_public_dns` | EC2 instance public DNS |
| `app_url` | Application URL |
| `iam_role_name` | Name of the EC2 IAM role |
| `instance_profile_name` | Name of the EC2 instance profile |
