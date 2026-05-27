# Compute Module

Provisions an EC2 instance with an IAM role (ECR pull + SSM access), instance profile, and an Elastic IP.

## Resources

- `aws_iam_role` — IAM role for the EC2 instance
- `aws_iam_role_policy` — ECR pull access policy
- `aws_iam_role_policy_attachment` — SSM Managed Instance Core policy
- `aws_iam_instance_profile` — Instance profile linking the IAM role
- `aws_instance` — EC2 instance with encrypted gp3 root volume
- `aws_eip` — Elastic IP attached to the instance

## Usage

```hcl
module "compute" {
  source = "../modules/compute"

  ami_id             = "ami-0abcdef1234567890"
  instance_type      = "t3.micro"
  subnet_id          = module.networking.subnet_id
  security_group_ids = [module.networking.security_group_id]
  ecr_repository_arn = "arn:aws:ecr:us-east-1:123456789012:repository/my-app"
  environment        = "production"
  project            = "my-app"
  role_name          = "my-app-ec2-role"
  instance_name      = "my-app"

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region     = "us-east-1"
    ecr_repository = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-app"
    app_port       = 3001
  }))
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `ami_id` | AMI ID for the EC2 instance | `string` | — | yes |
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` | no |
| `subnet_id` | Subnet ID for the EC2 instance | `string` | — | yes |
| `security_group_ids` | List of security group IDs | `list(string)` | — | yes |
| `ecr_repository_arn` | ARN of the ECR repository for IAM policy | `string` | — | yes |
| `environment` | Environment name | `string` | `"production"` | no |
| `project` | Project name for resource tagging | `string` | `"client-timesheet-app"` | no |
| `role_name` | Name of the IAM role for EC2 | `string` | `"client-timesheet-ec2-role"` | no |
| `instance_profile_name` | Name of the IAM instance profile | `string` | `"client-timesheet-ec2-profile"` | no |
| `instance_name` | Name tag for the EC2 instance | `string` | `"client-timesheet-app"` | no |
| `root_volume_size` | Root EBS volume size in GB | `number` | `20` | no |
| `user_data` | User data for the EC2 instance (base64-encoded) | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | EC2 instance public IP (Elastic IP) |
| `instance_public_dns` | EC2 instance public DNS |
| `app_url` | Application URL |
| `iam_role_name` | Name of the EC2 IAM role |
| `iam_role_arn` | ARN of the EC2 IAM role |
| `instance_profile_name` | Name of the instance profile |
