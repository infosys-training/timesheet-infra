# Networking Module

Manages the default VPC, a default subnet, and a configurable security group.

## Resources Created

| Resource | Description |
|----------|-------------|
| `aws_default_vpc` | Adopts the account's default VPC into Terraform management |
| `aws_default_subnet` | Adopts a default subnet in the specified availability zone |
| `aws_security_group` | Creates a security group with configurable ingress rules |

## Usage

```hcl
module "networking" {
  source = "../../modules/networking"

  availability_zone          = "us-east-1a"
  security_group_name        = "my-app-sg"
  security_group_description = "Security group for my application"
  environment                = "production"
  project                    = "my-app"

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
| `security_group_name` | Name of the security group | `string` | — | yes |
| `security_group_description` | Description of the security group | `string` | `"Managed by Terraform"` | no |
| `vpc_name` | Name tag for the default VPC | `string` | `"Default VPC"` | no |
| `subnet_name` | Name tag for the default subnet | `string` | `"Default Subnet"` | no |
| `ingress_rules` | List of ingress rule objects | `list(object)` | `[]` | no |
| `environment` | Environment name for tagging | `string` | — | yes |
| `project` | Project name for tagging | `string` | — | yes |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the default VPC |
| `subnet_id` | ID of the default subnet |
| `security_group_id` | ID of the security group |
