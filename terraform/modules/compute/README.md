# Compute Module

This module manages the EC2 compute resources for the Client Timesheet application, including the instance, IAM roles and policies, instance profile, and an Elastic IP.

## Resources Created

- `aws_instance` - EC2 instance running Amazon Linux 2023.
- `aws_eip` - Elastic IP associated with the instance.
- `aws_iam_role` - IAM role for EC2 with ECR pull and SSM access.
- `aws_iam_role_policy` - Inline policy granting ECR image pull permissions.
- `aws_iam_role_policy_attachment` - Attaches `AmazonSSMManagedInstanceCore` for Session Manager.
- `aws_iam_instance_profile` - Instance profile linking the IAM role to EC2.

## Usage

```hcl
module "compute" {
  source = "../modules/compute"

  environment            = "production"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [module.networking.security_group_id]
  subnet_id              = module.networking.subnet_id
  ecr_repository_url     = var.ecr_repository_url
  ecr_repository_arn     = var.ecr_repository_arn
  aws_region             = var.aws_region
  app_port               = 3001

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region     = var.aws_region
    ecr_repository = var.ecr_repository_url
    app_port       = 3001
  }))
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `environment` | Environment name | `string` | — | yes |
| `project` | Project name for resource tagging | `string` | `"client-timesheet-app"` | no |
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` | no |
| `instance_name` | Name tag for the EC2 instance | `string` | `"client-timesheet-app"` | no |
| `iam_role_name` | Name for the EC2 IAM role | `string` | `"client-timesheet-ec2-role"` | no |
| `instance_profile_name` | Name for the EC2 instance profile | `string` | `"client-timesheet-ec2-profile"` | no |
| `vpc_security_group_ids` | List of security group IDs | `list(string)` | — | yes |
| `subnet_id` | Subnet ID for the instance | `string` | — | yes |
| `ecr_repository_url` | ECR repository URL | `string` | — | yes |
| `ecr_repository_arn` | ECR repository ARN for IAM scoping | `string` | — | yes |
| `aws_region` | AWS region | `string` | — | yes |
| `app_port` | Application port | `number` | `3001` | no |
| `root_volume_size` | Root EBS volume size in GB | `number` | `20` | no |
| `user_data` | Base64-encoded user data script | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | EC2 instance public IP (Elastic IP) |
| `instance_public_dns` | EC2 instance public DNS |
| `app_url` | Application URL |
| `iam_role_arn` | ARN of the EC2 IAM role |
| `iam_role_name` | Name of the EC2 IAM role |
| `instance_profile_arn` | ARN of the EC2 instance profile |
