# Compute Module

Manages the EC2 instance, IAM roles, instance profile, and Elastic IP for the Client Timesheet application.

## Resources Created

- `aws_iam_role` - EC2 instance role with ECR pull permissions
- `aws_iam_role_policy` - ECR access policy attached to the role
- `aws_iam_role_policy_attachment` - SSM Managed Instance Core policy for Session Manager access
- `aws_iam_instance_profile` - Instance profile linking the IAM role to the EC2 instance
- `aws_instance` - The application EC2 instance
- `aws_eip` - Elastic IP for stable public addressing

## Usage

```hcl
module "compute" {
  source = "../modules/compute"

  environment            = "production"
  instance_type          = "t3.micro"
  ami_id                 = data.aws_ami.amazon_linux_2023.id
  vpc_security_group_ids = [module.networking.security_group_id]
  subnet_id              = module.networking.subnet_id
  ecr_repository_arn     = var.ecr_repository_arn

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
| `environment` | Environment name (e.g. production, staging) | `string` | n/a | yes |
| `project` | Project name for resource tagging | `string` | `"client-timesheet-app"` | no |
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` | no |
| `ami_id` | AMI ID for the EC2 instance | `string` | n/a | yes |
| `vpc_security_group_ids` | List of security group IDs to attach to the instance | `list(string)` | n/a | yes |
| `subnet_id` | Subnet ID where the instance will be launched | `string` | n/a | yes |
| `ecr_repository_arn` | ECR repository ARN for IAM policy scoping | `string` | n/a | yes |
| `user_data` | Base64-encoded user data script for the EC2 instance | `string` | `null` | no |
| `iam_role_name` | Name of the IAM role for the EC2 instance | `string` | `"client-timesheet-ec2-role"` | no |
| `instance_profile_name` | Name of the IAM instance profile | `string` | `"client-timesheet-ec2-profile"` | no |
| `instance_name` | Name tag for the EC2 instance | `string` | `"client-timesheet-app"` | no |
| `root_volume_size` | Root EBS volume size in GB | `number` | `20` | no |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | EC2 instance public IP (Elastic IP) |
| `instance_public_dns` | EC2 instance public DNS |
| `app_url` | Application URL |
| `iam_role_name` | Name of the EC2 IAM role |
| `iam_role_arn` | ARN of the EC2 IAM role |
