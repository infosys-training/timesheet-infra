# Compute Module

Provisions an EC2 instance with an IAM role (including ECR pull and SSM Session Manager
permissions), an instance profile, and an Elastic IP.

## Resources Created

- `aws_iam_role` — EC2 assume-role with configurable name
- `aws_iam_role_policy` — ECR pull access scoped to a specific repository
- `aws_iam_role_policy_attachment` — SSM Managed Instance Core policy for Session Manager
- `aws_iam_instance_profile` — instance profile bound to the IAM role
- `aws_instance` — EC2 instance with encrypted root volume and user data support
- `aws_eip` — Elastic IP associated with the instance

## Usage

```hcl
module "compute" {
  source = "../modules/compute"

  ami_id                 = "ami-0abcdef1234567890"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [module.networking.security_group_id]
  subnet_id              = module.networking.subnet_id
  ecr_repository_arn     = "arn:aws:ecr:us-east-1:123456789012:repository/my-app"
  iam_role_name          = "my-app-ec2-role"
  instance_profile_name  = "my-app-ec2-profile"
  instance_name          = "my-app"
  eip_name               = "my-app-eip"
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
| `ami_id` | AMI ID for the EC2 instance | `string` | — | yes |
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` | no |
| `vpc_security_group_ids` | List of security group IDs | `list(string)` | — | yes |
| `subnet_id` | Subnet ID for the instance | `string` | — | yes |
| `user_data` | User data (base64-encoded) | `string` | `null` | no |
| `root_volume_size` | Root EBS volume size in GB | `number` | `20` | no |
| `root_volume_type` | Root EBS volume type | `string` | `"gp3"` | no |
| `root_volume_encrypted` | Encrypt the root volume | `bool` | `true` | no |
| `ecr_repository_arn` | ECR repository ARN for IAM policy | `string` | — | yes |
| `iam_role_name` | Name for the EC2 IAM role | `string` | — | yes |
| `instance_profile_name` | Name for the instance profile | `string` | — | yes |
| `instance_name` | Name tag for the EC2 instance | `string` | — | yes |
| `eip_name` | Name tag for the Elastic IP | `string` | — | yes |
| `environment` | Environment name for tagging | `string` | — | yes |
| `project` | Project name for tagging | `string` | — | yes |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | ID of the EC2 instance |
| `eip_public_ip` | Public IP of the Elastic IP |
| `eip_public_dns` | Public DNS of the Elastic IP |
| `iam_role_name` | Name of the EC2 IAM role |
| `iam_role_arn` | ARN of the EC2 IAM role |
| `instance_profile_name` | Name of the EC2 instance profile |
