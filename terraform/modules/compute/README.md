# Compute Module

Provisions an EC2 instance with an IAM role (including ECR pull and SSM Session Manager access), instance profile, and Elastic IP.

## Usage

```hcl
module "compute" {
  source = "../modules/compute"

  ami_id                 = "ami-0abcdef1234567890"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [module.networking.security_group_id]
  subnet_id              = module.networking.subnet_id
  ecr_repository_arn     = "arn:aws:ecr:us-east-1:123456789012:repository/my-app"
  environment            = "production"
  project                = "my-app"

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
| `ami_id` | AMI ID for the EC2 instance | `string` | n/a | yes |
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` | no |
| `vpc_security_group_ids` | List of security group IDs | `list(string)` | n/a | yes |
| `subnet_id` | Subnet ID for the EC2 instance | `string` | n/a | yes |
| `user_data` | Base64-encoded user data script | `string` | `null` | no |
| `ecr_repository_arn` | ECR repository ARN for IAM policy scoping | `string` | n/a | yes |
| `instance_name` | Name tag for the EC2 instance | `string` | `"client-timesheet-app"` | no |
| `iam_role_name` | Name for the EC2 IAM role | `string` | `"client-timesheet-ec2-role"` | no |
| `instance_profile_name` | Name for the EC2 instance profile | `string` | `"client-timesheet-ec2-profile"` | no |
| `root_volume_size` | Size of the root EBS volume in GB | `number` | `20` | no |
| `root_volume_type` | Type of the root EBS volume | `string` | `"gp3"` | no |
| `root_volume_encrypted` | Whether to encrypt the root EBS volume | `bool` | `true` | no |
| `environment` | Environment name | `string` | n/a | yes |
| `project` | Project name for resource tagging | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | EC2 instance public IP (Elastic IP) |
| `instance_public_dns` | EC2 instance public DNS |
| `iam_role_name` | Name of the EC2 IAM role |
| `iam_role_arn` | ARN of the EC2 IAM role |
| `instance_profile_name` | Name of the EC2 instance profile |
