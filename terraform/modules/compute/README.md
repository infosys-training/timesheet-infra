# Compute Module

Provisions an EC2 instance with an IAM role (including ECR pull and SSM Session Manager access), an instance profile, and an Elastic IP.

## Resources Created

| Resource | Description |
|----------|-------------|
| `aws_iam_role` | IAM role for the EC2 instance with ECR pull and SSM permissions |
| `aws_iam_role_policy` | Inline policy granting ECR image pull access |
| `aws_iam_role_policy_attachment` | Attaches the SSM Managed Instance Core policy |
| `aws_iam_instance_profile` | Instance profile linking the IAM role to the EC2 instance |
| `aws_instance` | EC2 instance with encrypted root volume and user data support |
| `aws_eip` | Elastic IP associated with the instance |

## Usage

```hcl
module "compute" {
  source = "../../modules/compute"

  ami_id                = data.aws_ami.amazon_linux_2023.id
  instance_type         = "t3.micro"
  subnet_id             = module.networking.subnet_id
  security_group_ids    = [module.networking.security_group_id]
  ecr_repository_arn    = var.ecr_repository_arn
  instance_name         = "my-app"
  iam_role_name         = "my-app-ec2-role"
  instance_profile_name = "my-app-ec2-profile"
  environment           = "production"
  project               = "my-app"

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
| `ami_id` | AMI ID for the EC2 instance | `string` | — | yes |
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` | no |
| `subnet_id` | Subnet ID to launch the instance in | `string` | — | yes |
| `security_group_ids` | List of security group IDs | `list(string)` | — | yes |
| `ecr_repository_arn` | ARN of the ECR repository for IAM policy | `string` | — | yes |
| `user_data` | Base64-encoded user data script | `string` | `null` | no |
| `root_volume_size` | Root EBS volume size in GB | `number` | `20` | no |
| `root_volume_type` | Root EBS volume type | `string` | `"gp3"` | no |
| `instance_name` | Name tag for the EC2 instance | `string` | — | yes |
| `iam_role_name` | Name of the IAM role | `string` | — | yes |
| `instance_profile_name` | Name of the IAM instance profile | `string` | — | yes |
| `environment` | Environment name for tagging | `string` | — | yes |
| `project` | Project name for tagging | `string` | — | yes |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | Elastic IP public address |
| `instance_public_dns` | Elastic IP public DNS |
| `app_url` | HTTP URL via Elastic IP |
| `iam_role_arn` | ARN of the EC2 IAM role |
| `iam_role_name` | Name of the EC2 IAM role |
| `instance_profile_name` | Name of the IAM instance profile |
