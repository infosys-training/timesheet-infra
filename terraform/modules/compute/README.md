# Compute Module

This module manages the compute resources for the application, including an EC2 instance with an associated IAM role (for ECR pull and SSM access), instance profile, and an Elastic IP address.

## Resources Created

- `aws_iam_role` - IAM role for the EC2 instance
- `aws_iam_role_policy` - ECR pull access policy attached to the role
- `aws_iam_role_policy_attachment` - SSM Managed Instance Core policy for Session Manager access
- `aws_iam_instance_profile` - Instance profile linking the IAM role to EC2
- `aws_instance` - EC2 instance with encrypted root volume
- `aws_eip` - Elastic IP for stable public addressing

## Usage

```hcl
module "compute" {
  source = "../../modules/compute"

  ami_id                = "ami-0abcdef1234567890"
  instance_type         = "t3.micro"
  instance_name         = "my-app"
  subnet_id             = module.networking.subnet_id
  security_group_ids    = [module.networking.security_group_id]
  ecr_repository_arn    = "arn:aws:ecr:us-east-1:123456789012:repository/my-app"
  iam_role_name         = "my-app-ec2-role"
  instance_profile_name = "my-app-ec2-profile"
  environment           = "production"
  project               = "my-app"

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
| ami_id | AMI ID for the EC2 instance | `string` | - | yes |
| instance_type | EC2 instance type | `string` | `"t3.micro"` | no |
| instance_name | Name tag for the EC2 instance | `string` | - | yes |
| subnet_id | Subnet ID to launch the instance in | `string` | - | yes |
| security_group_ids | List of security group IDs to attach | `list(string)` | - | yes |
| ecr_repository_arn | ARN of the ECR repository for IAM policy | `string` | - | yes |
| iam_role_name | Name for the EC2 IAM role | `string` | - | yes |
| instance_profile_name | Name for the EC2 instance profile | `string` | - | yes |
| root_volume_size | Size of the root EBS volume in GB | `number` | `20` | no |
| root_volume_type | Type of the root EBS volume | `string` | `"gp3"` | no |
| user_data | Base64-encoded user data script | `string` | `null` | no |
| environment | Environment name for tagging | `string` | `"production"` | no |
| project | Project name for tagging | `string` | `"client-timesheet-app"` | no |

## Outputs

| Name | Description |
|------|-------------|
| instance_id | ID of the EC2 instance |
| instance_public_ip | Public IP address (Elastic IP) |
| instance_public_dns | Public DNS name (Elastic IP) |
| iam_role_arn | ARN of the EC2 IAM role |
| iam_role_name | Name of the EC2 IAM role |
| instance_profile_arn | ARN of the instance profile |
