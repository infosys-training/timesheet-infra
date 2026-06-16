# Networking Module

Manages the VPC, subnet, and security group resources for the application.

## Resources Created

- **Default VPC** — Adopts the AWS account's default VPC
- **Default Subnet** — Adopts the default subnet in the first available AZ
- **Security Group** — Configurable ingress rules with full egress

## Usage

```hcl
module "networking" {
  source = "../modules/networking"

  environment = "production"
  project     = "client-timesheet-app"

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
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `environment` | Environment name | `string` | — |
| `project` | Project name for tags | `string` | `"client-timesheet-app"` |
| `security_group_name` | Security group name | `string` | `"client-timesheet-app-sg"` |
| `security_group_description` | Security group description | `string` | `"Security group for Client Timesheet App"` |
| `ingress_rules` | List of ingress rules | `list(object)` | HTTP + HTTPS on 0.0.0.0/0 |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the default VPC |
| `subnet_id` | ID of the default subnet |
| `security_group_id` | ID of the application security group |
