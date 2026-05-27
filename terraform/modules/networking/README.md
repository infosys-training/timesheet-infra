# Networking Module

Provisions default VPC, subnet, and a security group with configurable ingress rules.

## Input Variables

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `environment` | `string` | — | Environment name |
| `project_name` | `string` | `"client-timesheet-app"` | Project name used for resource naming |
| `ingress_ports` | `list(number)` | `[80, 443]` | List of ingress ports to allow |
| `tags` | `map(string)` | `{}` | Additional tags to apply to resources |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the default VPC |
| `subnet_id` | ID of the default subnet |
| `security_group_id` | ID of the application security group |
| `availability_zone` | First available availability zone |

## Usage Example

```hcl
module "networking" {
  source       = "../modules/networking"
  environment  = "production"
  project_name = "client-timesheet-app"
}
```
