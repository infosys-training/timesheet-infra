# Compute Module

Provisions an EC2 instance with an IAM role (ECR pull + SSM Session Manager), an instance profile, and an Elastic IP.

## Resources

- `aws_instance` - EC2 instance running the latest Amazon Linux 2023 AMI
- `aws_eip` - Elastic IP associated with the instance
- `aws_iam_role` - IAM role with ECR pull and SSM access
- `aws_iam_role_policy` - Inline policy granting ECR image pull permissions
- `aws_iam_role_policy_attachment` - Attaches the SSM Managed Instance Core policy
- `aws_iam_instance_profile` - Instance profile linking the role to the EC2 instance

## Usage

```hcl
module "compute" {
  source = "../../modules/compute"

  instance_type      = "t3.micro"
  subnet_id          = module.networking.subnet_id
  security_group_ids = [module.networking.security_group_id]
  ecr_repository_arn = "arn:aws:ecr:us-east-1:123456789012:repository/my-app"
  environment        = "production"
  project            = "my-app"

  user_data_base64 = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region     = "us-east-1"
    ecr_repository = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-app"
    app_port       = 3001
  }))
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` | no |
| `subnet_id` | Subnet ID to launch the instance in | `string` | n/a | yes |
| `security_group_ids` | List of security group IDs | `list(string)` | n/a | yes |
| `ecr_repository_arn` | ECR repository ARN for IAM policy | `string` | n/a | yes |
| `user_data_base64` | Base64-encoded user data script | `string` | `null` | no |
| `root_volume_size` | Root EBS volume size in GB | `number` | `20` | no |
| `root_volume_type` | Root EBS volume type | `string` | `"gp3"` | no |
| `environment` | Environment name | `string` | n/a | yes |
| `project` | Project name for tagging | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | Elastic IP address |
| `instance_public_dns` | Public DNS name |
| `app_url` | Application URL (http://) |
| `iam_role_name` | Name of the EC2 IAM role |
| `iam_role_arn` | ARN of the EC2 IAM role |
| `instance_profile_name` | Name of the instance profile |
