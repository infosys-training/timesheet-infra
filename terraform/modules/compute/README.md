# Compute Module

Provisions an EC2 instance with an Elastic IP, an IAM role with ECR pull and SSM
Session Manager permissions, and an instance profile.

## Resources Created

- `aws_iam_role` — EC2 assume-role with configurable name
- `aws_iam_role_policy` — ECR pull access scoped to a specific repository
- `aws_iam_role_policy_attachment` — SSM Managed Instance Core policy
- `aws_iam_instance_profile` — Instance profile linking the role to the EC2 instance
- `aws_instance` — EC2 instance (Amazon Linux 2023, encrypted gp3 root volume)
- `aws_eip` — Elastic IP attached to the instance

## Usage

```hcl
module "compute" {
  source = "../../modules/compute"

  instance_name         = "my-app"
  instance_type         = "t3.micro"
  vpc_security_group_ids = [module.networking.security_group_id]
  subnet_id             = module.networking.subnet_id
  iam_role_name         = "my-app-ec2-role"
  instance_profile_name = "my-app-ec2-profile"
  ecr_repository_arn    = "arn:aws:ecr:us-east-1:123456789012:repository/my-app"

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region     = "us-east-1"
    ecr_repository = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-app"
    app_port       = 3001
  }))

  tags = {
    Environment = "production"
    Project     = "my-app"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `instance_name` | Name tag for the EC2 instance | `string` | — | **yes** |
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` | no |
| `vpc_security_group_ids` | List of security group IDs | `list(string)` | — | **yes** |
| `subnet_id` | Subnet ID to launch the instance in | `string` | — | **yes** |
| `iam_role_name` | Name of the IAM role | `string` | — | **yes** |
| `instance_profile_name` | Name of the IAM instance profile | `string` | — | **yes** |
| `ecr_repository_arn` | ECR repository ARN for IAM policy scoping | `string` | — | **yes** |
| `root_volume_size` | Size of the root EBS volume in GB | `number` | `20` | no |
| `root_volume_type` | Type of the root EBS volume | `string` | `"gp3"` | no |
| `user_data` | Base64-encoded user data script | `string` | `null` | no |
| `tags` | Additional tags to apply to resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | Public IP (Elastic IP) |
| `instance_public_dns` | Public DNS (Elastic IP) |
| `iam_role_name` | Name of the IAM role |
| `iam_role_arn` | ARN of the IAM role |
| `instance_profile_name` | Name of the IAM instance profile |
