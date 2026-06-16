# Networking Module

Manages the default VPC, default subnet, and a configurable security group.

## Resources

- `aws_default_vpc` - Adopts and tags the default VPC
- `aws_default_subnet` - Adopts and tags the default subnet in the first available AZ
- `aws_security_group` - Creates a security group with configurable ingress rules and full egress

## Usage

```hcl
module "networking" {
  source = "../../modules/networking"

  security_group_name        = "my-app-sg"
  security_group_description = "Security group for My App"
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
| `security_group_name` | Name of the security group | `string` | n/a | yes |
| `security_group_description` | Description of the security group | `string` | `"Managed by Terraform"` | no |
| `ingress_rules` | List of ingress rules | `list(object)` | `[]` | no |
| `environment` | Environment name | `string` | n/a | yes |
| `project` | Project name for tagging | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the default VPC |
| `subnet_id` | ID of the default subnet |
| `security_group_id` | ID of the application security group |
| `availability_zone` | Availability zone of the default subnet |
