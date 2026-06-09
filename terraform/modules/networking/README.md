# Networking Module

Provisions the core networking infrastructure for the Client Timesheet application, including the default VPC, a default subnet, and a security group with HTTP/HTTPS ingress rules.

## Resources Created

- **Default VPC** (`aws_default_vpc`) - Adopts the AWS default VPC.
- **Default Subnet** (`aws_default_subnet`) - Adopts the default subnet in the first available AZ.
- **Security Group** (`aws_security_group`) - Allows inbound HTTP (80) and HTTPS (443) traffic with unrestricted egress.

## Usage

```hcl
module "networking" {
  source = "../modules/networking"

  environment = "production"
  project     = "client-timesheet-app"
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `environment` | Environment name (e.g., production, staging) | `string` | `"production"` |
| `project` | Project name for resource tagging | `string` | `"client-timesheet-app"` |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the default VPC |
| `subnet_id` | ID of the default subnet |
| `security_group_id` | ID of the application security group |
| `availability_zone` | Availability zone of the default subnet |
