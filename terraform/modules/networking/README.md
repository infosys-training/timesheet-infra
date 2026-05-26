# Networking Module

This module manages the networking resources for the application, including the default VPC, a default subnet, and a security group with configurable ingress rules.

## Resources Created

- `aws_default_vpc` - Adopts and tags the default VPC
- `aws_default_subnet` - Adopts and tags a default subnet in the specified AZ
- `aws_security_group` - Creates a security group with configurable ingress rules and open egress

## Usage

```hcl
module "networking" {
  source = "../../modules/networking"

  availability_zone          = "us-east-1a"
  security_group_name        = "my-app-sg"
  security_group_description = "Security group for My App"
  environment                = "production"
  project                    = "my-app"

  ingress_rules = [
    {
      description = "HTTP"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "HTTPS"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| vpc_name | Name tag for the default VPC | `string` | `"Default VPC"` | no |
| subnet_name | Name tag for the default subnet | `string` | `"Default Subnet"` | no |
| availability_zone | Availability zone for the default subnet | `string` | - | yes |
| security_group_name | Name for the security group | `string` | - | yes |
| security_group_description | Description for the security group | `string` | `"Managed security group"` | no |
| ingress_rules | List of ingress rules for the security group | `list(object)` | `[]` | no |
| environment | Environment name for tagging | `string` | `"production"` | no |
| project | Project name for tagging | `string` | `"client-timesheet-app"` | no |

## Outputs

| Name | Description |
|------|-------------|
| vpc_id | ID of the default VPC |
| subnet_id | ID of the default subnet |
| security_group_id | ID of the security group |
