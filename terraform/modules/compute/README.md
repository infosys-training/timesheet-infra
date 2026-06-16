# Compute Module

Provisions an EC2 instance with an IAM role (ECR pull + SSM Session Manager), instance profile, and an Elastic IP.

## Resources Created

- `aws_iam_role` — EC2 assume-role with configurable name.
- `aws_iam_role_policy` — ECR pull access scoped to a specific repository.
- `aws_iam_role_policy_attachment` — SSM Managed Instance Core policy for Session Manager access.
- `aws_iam_instance_profile` — Instance profile linking the IAM role.
- `aws_instance` — EC2 instance using the latest Amazon Linux 2023 AMI.
- `aws_eip` — Elastic IP attached to the instance.

## Usage

```hcl
module "compute" {
  source = "../modules/compute"

  instance_type          = "t3.micro"
  instance_name          = "my-app"
  iam_role_name          = "my-app-ec2-role"
  instance_profile_name  = "my-app-ec2-profile"
  vpc_security_group_ids = [module.networking.security_group_id]
  subnet_id              = module.networking.subnet_id
  ecr_repository_arn     = module.container_registry.repository_arn

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region     = var.aws_region
    ecr_repository = var.ecr_repository_url
    app_port       = var.app_port
  }))

  environment = "production"
  project     = "my-app"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` | no |
| `instance_name` | Name tag for the EC2 instance | `string` | — | yes |
| `iam_role_name` | Name of the IAM role for the EC2 instance | `string` | — | yes |
| `instance_profile_name` | Name of the IAM instance profile | `string` | — | yes |
| `vpc_security_group_ids` | List of security group IDs to attach | `list(string)` | — | yes |
| `subnet_id` | Subnet ID to launch the instance in | `string` | — | yes |
| `ecr_repository_arn` | ECR repository ARN for IAM policy scoping | `string` | — | yes |
| `root_volume_size` | Root EBS volume size in GB | `number` | `20` | no |
| `root_volume_type` | Root EBS volume type | `string` | `"gp3"` | no |
| `user_data` | Base64-encoded user data script | `string` | `null` | no |
| `environment` | Environment name (e.g. production, staging) | `string` | — | yes |
| `project` | Project name for resource tagging | `string` | — | yes |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | Elastic IP public address |
| `instance_public_dns` | Elastic IP public DNS |
| `iam_role_name` | Name of the EC2 IAM role |
| `iam_role_arn` | ARN of the EC2 IAM role |
| `instance_profile_name` | Name of the IAM instance profile |
