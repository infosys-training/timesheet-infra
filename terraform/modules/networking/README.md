# Networking Module

Manages the default VPC, default subnet, and a configurable security group.

## Resources Created

- `aws_default_vpc` — Adopts the default VPC and applies tags.
- `aws_default_subnet` — Adopts the default subnet in the first available AZ.
- `aws_security_group` — Creates a security group with configurable ingress rules and full egress.

## Usage

```hcl
module "networking" {
  source = "../modules/networking"

  security_group_name        = "my-app-sg"
  security_group_description = "Security group for my app"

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
|------|-------------|------|---------|----------|
| `security_group_name` | Name of the security group | `string` | — | yes |
| `security_group_description` | Description of the security group | `string` | `"Managed by Terraform"` | no |
| `ingress_rules` | List of ingress rule objects (`description`, `from_port`, `to_port`, `protocol`, `cidr_blocks`) | `list(object)` | `[]` | no |
| `environment` | Environment name (e.g. production, staging) | `string` | — | yes |
| `project` | Project name for resource tagging | `string` | — | yes |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the default VPC |
| `subnet_id` | ID of the default subnet |
| `security_group_id` | ID of the security group |
| `availability_zone` | Availability zone of the default subnet |
