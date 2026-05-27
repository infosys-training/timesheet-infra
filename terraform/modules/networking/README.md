# Networking Module

Manages the default VPC, a default subnet, and a configurable security group.

## Resources

- `aws_default_vpc` — Adopts the default VPC
- `aws_default_subnet` — Adopts a default subnet in the specified availability zone
- `aws_security_group` — Creates a security group with configurable ingress rules and full egress

## Usage

```hcl
module "networking" {
  source = "../modules/networking"

  availability_zone = "us-east-1a"
  sg_name           = "my-app-sg"
  sg_description    = "Security group for my application"
  environment       = "production"
  project           = "my-app"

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
| `availability_zone` | Availability zone for the default subnet | `string` | — | yes |
| `sg_name` | Name of the security group | `string` | — | yes |
| `sg_description` | Description of the security group | `string` | `"Managed by Terraform"` | no |
| `ingress_rules` | List of ingress rules for the security group | `list(object)` | HTTP + HTTPS on `0.0.0.0/0` | no |
| `environment` | Environment name | `string` | `"production"` | no |
| `project` | Project name for resource tagging | `string` | `"client-timesheet-app"` | no |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the default VPC |
| `subnet_id` | ID of the default subnet |
| `security_group_id` | ID of the security group |
