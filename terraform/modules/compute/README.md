# Compute Module

Manages the EC2 instance, IAM roles, instance profile, and Elastic IP for the application.

## Resources Created

- **IAM Role** — EC2 role with ECR pull and SSM Session Manager permissions
- **IAM Instance Profile** — Links the role to the EC2 instance
- **EC2 Instance** — Amazon Linux 2023 instance with encrypted gp3 root volume
- **Elastic IP** — Static public IP attached to the instance

## Usage

```hcl
module "compute" {
  source = "../modules/compute"

  environment        = "production"
  instance_type      = "t3.micro"
  subnet_id          = module.networking.subnet_id
  vpc_security_group_ids = [module.networking.security_group_id]
  ecr_repository_arn = var.ecr_repository_arn
  ecr_repository_url = var.ecr_repository_url
  aws_region         = var.aws_region
  app_port           = 3001

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region     = var.aws_region
    ecr_repository = var.ecr_repository_url
    app_port       = 3001
  }))
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `environment` | Environment name | `string` | — |
| `project` | Project name for tags | `string` | `"client-timesheet-app"` |
| `instance_name` | Name tag for the EC2 instance | `string` | `"client-timesheet-app"` |
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` |
| `subnet_id` | Subnet ID for the instance | `string` | — |
| `vpc_security_group_ids` | Security group IDs | `list(string)` | — |
| `iam_role_name` | IAM role name | `string` | `"client-timesheet-ec2-role"` |
| `instance_profile_name` | Instance profile name | `string` | `"client-timesheet-ec2-profile"` |
| `ecr_repository_arn` | ECR repo ARN for IAM policy | `string` | — |
| `ecr_repository_url` | ECR repo URL | `string` | — |
| `aws_region` | AWS region | `string` | `"us-east-1"` |
| `app_port` | Application port | `number` | `3001` |
| `user_data` | Base64-encoded user data | `string` | `""` |
| `root_volume_size` | Root volume size (GB) | `number` | `20` |
| `root_volume_type` | Root volume type | `string` | `"gp3"` |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | Elastic IP public address |
| `instance_public_dns` | Elastic IP public DNS |
| `app_url` | Application URL (http://...) |
| `iam_role_name` | EC2 IAM role name |
| `iam_role_arn` | EC2 IAM role ARN |
