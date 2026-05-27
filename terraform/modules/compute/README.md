# Compute Module

Provisions an EC2 instance with an IAM role (SSM + ECR pull access), instance profile, and an Elastic IP.

## Resources Created

- `aws_iam_role` - IAM role for the EC2 instance with ECR pull and SSM access
- `aws_iam_role_policy` - Inline policy granting ECR pull permissions
- `aws_iam_role_policy_attachment` - Attaches the AmazonSSMManagedInstanceCore managed policy
- `aws_iam_instance_profile` - Instance profile linking the IAM role to the EC2 instance
- `aws_instance` - EC2 instance with encrypted gp3 root volume
- `aws_eip` - Elastic IP associated with the instance

## Usage

```hcl
module "compute" {
  source = "../../modules/compute"

  ami_id                 = "ami-0abcdef1234567890"
  instance_type          = "t3.micro"
  subnet_id              = module.networking.subnet_id
  vpc_security_group_ids = [module.networking.security_group_id]
  ecr_repository_arn     = "arn:aws:ecr:us-east-1:123456789012:repository/my-app"

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region     = "us-east-1"
    ecr_repository = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-app"
    app_port       = 3001
  }))

  instance_name         = "my-app"
  eip_name              = "my-app-eip"
  iam_role_name         = "my-app-ec2-role"
  instance_profile_name = "my-app-ec2-profile"

  environment = "production"
  project     = "my-app"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `ami_id` | AMI ID for the EC2 instance | `string` | n/a | yes |
| `instance_type` | EC2 instance type | `string` | `"t3.micro"` | no |
| `subnet_id` | Subnet ID for the EC2 instance | `string` | n/a | yes |
| `vpc_security_group_ids` | List of security group IDs to attach | `list(string)` | n/a | yes |
| `user_data` | Base64-encoded user data script | `string` | `null` | no |
| `ecr_repository_arn` | ECR repository ARN for IAM policy scoping | `string` | n/a | yes |
| `root_volume_size` | Size of the root EBS volume in GB | `number` | `20` | no |
| `instance_name` | Name tag for the EC2 instance | `string` | n/a | yes |
| `eip_name` | Name tag for the Elastic IP | `string` | n/a | yes |
| `iam_role_name` | Name for the EC2 IAM role | `string` | n/a | yes |
| `instance_profile_name` | Name for the IAM instance profile | `string` | n/a | yes |
| `environment` | Environment name for resource tagging | `string` | `"production"` | no |
| `project` | Project name for resource tagging | `string` | `"client-timesheet-app"` | no |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | EC2 instance ID |
| `instance_public_ip` | EC2 instance public IP (Elastic IP) |
| `instance_public_dns` | EC2 instance public DNS |
| `app_url` | Application URL via Elastic IP |
| `iam_role_name` | Name of the EC2 IAM role |
| `iam_role_arn` | ARN of the EC2 IAM role |
| `security_group_id` | IDs of the security groups attached to the instance |
