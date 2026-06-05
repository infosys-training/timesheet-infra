# Networking Module

Manages the default VPC, a default subnet, and a configurable security group.

## Resources Created

- `aws_default_vpc` — Adopts the AWS default VPC
- `aws_default_subnet` — Adopts a default subnet in the first available AZ
- `aws_security_group` — Creates a security group with configurable ingress rules and full egress

## Usage

```hcl
module "networking" {
  source = "../../modules/networking"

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
    },
  ]

  tags = {
    Environment = "production"
    Project     = "my-app"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `vpc_tags` | Tags to apply to the default VPC | `map(string)` | `{ Name = "Default VPC" }` | no |
| `subnet_availability_zone_index` | Index into the list of available AZs for the default subnet | `number` | `0` | no |
| `subnet_tags` | Tags to apply to the default subnet | `map(string)` | `{ Name = "Default Subnet" }` | no |
| `security_group_name` | Name of the security group | `string` | — | **yes** |
| `security_group_description` | Description of the security group | `string` | `"Managed by Terraform"` | no |
| `ingress_rules` | List of ingress rule objects (`description`, `from_port`, `to_port`, `protocol`, `cidr_blocks`) | `list(object)` | `[]` | no |
| `tags` | Additional tags to apply to resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the default VPC |
| `subnet_id` | ID of the default subnet |
| `security_group_id` | ID of the security group |
| `availability_zone` | Availability zone of the default subnet |
