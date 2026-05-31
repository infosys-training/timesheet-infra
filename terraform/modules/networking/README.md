# Networking Module

Manages the default VPC, default subnet, and a configurable security group with dynamic ingress/egress rules.

## Usage

```hcl
module "networking" {
  source = "../modules/networking"

  availability_zone          = "us-east-1a"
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
    },
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `availability_zone` | Availability zone for the default subnet | `string` | n/a | yes |
| `vpc_name` | Name tag for the default VPC | `string` | `"Default VPC"` | no |
| `subnet_name` | Name tag for the default subnet | `string` | `"Default Subnet"` | no |
| `security_group_name` | Name of the security group | `string` | n/a | yes |
| `security_group_description` | Description of the security group | `string` | `"Managed by Terraform"` | no |
| `ingress_rules` | List of ingress rules for the security group | `list(object)` | `[]` | no |
| `egress_rules` | List of egress rules for the security group | `list(object)` | Allow all outbound | no |
| `environment` | Environment name | `string` | n/a | yes |
| `project` | Project name for resource tagging | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the default VPC |
| `subnet_id` | ID of the default subnet |
| `security_group_id` | ID of the security group |
