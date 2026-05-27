# Networking Module

Manages the default VPC, a default subnet, and a configurable security group.

## Resources Created

- `aws_default_vpc` - Adopts and tags the account's default VPC
- `aws_default_subnet` - Adopts and tags the default subnet in the specified availability zone
- `aws_security_group` - Creates a security group with configurable ingress rules and full egress

## Usage

```hcl
module "networking" {
  source = "../../modules/networking"

  availability_zone          = "us-east-1a"
  security_group_name        = "my-app-sg"
  security_group_description = "Security group for My App"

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

  environment = "production"
  project     = "my-app"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `availability_zone` | Availability zone for the default subnet | `string` | n/a | yes |
| `security_group_name` | Name of the security group | `string` | n/a | yes |
| `security_group_description` | Description of the security group | `string` | `"Managed by Terraform"` | no |
| `ingress_rules` | List of ingress rules for the security group | `list(object({...}))` | `[]` | no |
| `environment` | Environment name for resource tagging | `string` | `"production"` | no |
| `project` | Project name for resource tagging | `string` | `"client-timesheet-app"` | no |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the default VPC |
| `subnet_id` | ID of the default subnet |
| `security_group_id` | ID of the security group |
