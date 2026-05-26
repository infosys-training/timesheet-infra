# Networking Module

Manages core networking resources for the Client Timesheet application, including the default VPC, a default subnet, and a security group with HTTP/HTTPS ingress rules.

## Resources Created

| Resource | Description |
|----------|-------------|
| `aws_default_vpc` | Adopts and tags the default VPC |
| `aws_default_subnet` | Adopts and tags the default subnet in the first available AZ |
| `aws_security_group` | Application security group with HTTP (80) and HTTPS (443) ingress |

## Usage

```hcl
module "networking" {
  source = "../modules/networking"

  environment             = "production"
  project_name            = "client-timesheet-app"
  security_group_name     = "client-timesheet-app-sg"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `environment` | Environment name (e.g. production, staging) | `string` | `"production"` | no |
| `project_name` | Project name for resource tagging | `string` | `"client-timesheet-app"` | no |
| `security_group_name` | Name for the application security group | `string` | `"client-timesheet-app-sg"` | no |
| `security_group_description` | Description for the application security group | `string` | `"Security group for Client Timesheet App"` | no |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the default VPC |
| `subnet_id` | ID of the default subnet |
| `security_group_id` | ID of the application security group |
| `availability_zone` | Availability zone of the default subnet |
