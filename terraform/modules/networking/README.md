# Networking Module

Manages the VPC, subnet, and security group resources for the Client Timesheet application.

## Resources Created

- `aws_default_vpc` - Adopts the default VPC
- `aws_default_subnet` - Adopts the default subnet in the specified availability zone
- `aws_security_group` - Application security group allowing HTTP/HTTPS ingress and all egress

## Usage

```hcl
module "networking" {
  source = "../modules/networking"

  availability_zone = "us-east-1a"
  environment       = "production"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `availability_zone` | Availability zone for the default subnet | `string` | n/a | yes |
| `environment` | Environment name (e.g. production, staging) | `string` | n/a | yes |
| `project` | Project name for resource tagging | `string` | `"client-timesheet-app"` | no |
| `security_group_name` | Name of the application security group | `string` | `"client-timesheet-app-sg"` | no |
| `security_group_description` | Description of the application security group | `string` | `"Security group for Client Timesheet App"` | no |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the default VPC |
| `subnet_id` | ID of the default subnet |
| `security_group_id` | ID of the application security group |
