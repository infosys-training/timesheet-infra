# Networking Module

Manages the default VPC, default subnet, and an application security group with HTTP/HTTPS ingress.

## Resources Created

- `aws_default_vpc` — Adopts the default VPC
- `aws_default_subnet` — Adopts the default subnet in the first available AZ
- `aws_security_group` — Application security group allowing HTTP (80) and HTTPS (443) ingress, all egress

## Usage

```hcl
module "networking" {
  source = "../modules/networking"

  security_group_name        = "my-app-sg"
  security_group_description = "Security group for My App"
  environment                = "production"
  project                    = "my-app"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `security_group_name` | Name of the application security group | `string` | — | yes |
| `security_group_description` | Description of the application security group | `string` | `"Security group for application"` | no |
| `environment` | Environment name (e.g., production, staging) | `string` | — | yes |
| `project` | Project name for resource tagging | `string` | — | yes |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the default VPC |
| `subnet_id` | ID of the default subnet |
| `security_group_id` | ID of the application security group |
| `availability_zone` | Availability zone of the default subnet |
