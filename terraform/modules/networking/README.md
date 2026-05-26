# Networking Module

This module manages the networking resources for the Client Timesheet application, including the default VPC, subnet, and security group configuration.

## Resources Created

- **Default VPC** - Adopts the AWS default VPC for the region
- **Default Subnet** - Adopts the default subnet in the first available AZ
- **Security Group** - Application security group allowing HTTP/HTTPS ingress and all egress

## Usage

```hcl
module "networking" {
  source = "../modules/networking"

  environment            = "production"
  project                = "client-timesheet-app"
  security_group_name    = "client-timesheet-app-sg"
  security_group_description = "Security group for Client Timesheet App"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| environment | Environment name (e.g., production, staging) | `string` | `"production"` | no |
| project | Project name for resource tagging | `string` | `"client-timesheet-app"` | no |
| security_group_name | Name of the security group | `string` | `"client-timesheet-app-sg"` | no |
| security_group_description | Description of the security group | `string` | `"Security group for Client Timesheet App"` | no |

## Outputs

| Name | Description |
|------|-------------|
| vpc_id | ID of the default VPC |
| subnet_id | ID of the default subnet |
| security_group_id | ID of the application security group |
| availability_zone | Availability zone of the default subnet |
