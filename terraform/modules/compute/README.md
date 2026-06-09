# Compute Module

Provisions an EC2 instance with IAM roles for ECR pull access and SSM Session Manager, plus an Elastic IP.

## Resources Created

- `aws_iam_role` — EC2 instance role with ECR pull and SSM policies
- `aws_iam_role_policy` — Scoped ECR pull permissions
- `aws_iam_role_policy_attachment` — SSM Managed Instance Core policy
- `aws_iam_instance_profile` — Instance profile for the EC2 role
- `aws_instance` — EC2 instance (Amazon Linux 2023, gp3 encrypted root volume)
- `aws_eip` — Elastic IP associated with the instance

## Usage

```hcl
module "compute" {
  source = "../modules/compute"

  aws_region            = "us-east-1"
  environment           = "production"
  project               = "my-app"
  instance_name         = "my-app"
  instance_type         = "t3.micro"
  security_group_id     = module.networking.security_group_id
  subnet_id             = module.networking.subnet_id
  iam_role_name         = "my-app-ec2-role"
  instance_profile_name = "my-app-ec2-profile"
  ecr_repository_arn    = "arn:aws:ecr:us-east-1:123456789012:repository/my-app"
  ecr_repository_url    = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-app"
  app_port              = 3001
  user_data_template_path = "${path.module}/user_data.sh"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `aws_region` | AWS region for resources | `string` | — | yes |
| `environment` | Environment name | `string` | — | yes |
| `project` | Project name for resource tagging | `string` | — | yes |
| `instance_name` | Name tag for the EC2 instance | `string` | — | yes |
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` | no |
| `root_volume_size` | Root EBS volume size in GB | `number` | `20` | no |
| `security_group_id` | Security group ID to attach | `string` | — | yes |
| `subnet_id` | Subnet ID to launch in | `string` | — | yes |
| `iam_role_name` | Name for the EC2 IAM role | `string` | — | yes |
| `instance_profile_name` | Name for the instance profile | `string` | — | yes |
| `ecr_repository_arn` | ECR repository ARN for IAM policy | `string` | — | yes |
| `ecr_repository_url` | ECR repository URL | `string` | — | yes |
| `app_port` | Application port | `number` | `3001` | no |
| `user_data_template_path` | Path to user data shell script template | `string` | — | yes |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | Elastic IP address |
| `instance_public_dns` | Elastic IP public DNS |
| `app_url` | Application URL (http://EIP) |
| `iam_role_name` | EC2 IAM role name |
| `iam_role_arn` | EC2 IAM role ARN |
| `instance_profile_name` | EC2 instance profile name |
