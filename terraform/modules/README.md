# Terraform Modules

Reusable modules extracted from the root Terraform stacks.

## Modules

| Module | Description | Used By |
|--------|-------------|---------|
| [networking](./networking/) | VPC, subnet, and security group | `infrastructure/` |
| [compute](./compute/) | EC2 instance, IAM roles, Elastic IP | `infrastructure/` |
| [container_registry](./container_registry/) | ECR repository and lifecycle policies | `bootstrap/` |

## State Migration

After merging this refactor, you **must** run the following `terraform state mv`
commands to migrate existing resources into the new module addresses. Without
this step, `terraform plan` will show resources being destroyed and recreated.

### Bootstrap Stack

```bash
cd terraform/bootstrap

terraform state mv 'aws_ecr_repository.app' 'module.container_registry.aws_ecr_repository.app'
terraform state mv 'aws_ecr_lifecycle_policy.app' 'module.container_registry.aws_ecr_lifecycle_policy.app'
```

### Infrastructure Stack

```bash
cd terraform/infrastructure

# Networking resources
terraform state mv 'data.aws_availability_zones.available' 'module.networking.data.aws_availability_zones.available'
terraform state mv 'aws_default_vpc.default' 'module.networking.aws_default_vpc.default'
terraform state mv 'aws_default_subnet.default' 'module.networking.aws_default_subnet.default'
terraform state mv 'aws_security_group.app' 'module.networking.aws_security_group.app'

# Compute resources
terraform state mv 'data.aws_ami.amazon_linux_2023' 'module.compute.data.aws_ami.amazon_linux_2023'
terraform state mv 'aws_iam_role.ec2_role' 'module.compute.aws_iam_role.ec2_role'
terraform state mv 'aws_iam_role_policy.ecr_policy' 'module.compute.aws_iam_role_policy.ecr_policy'
terraform state mv 'aws_iam_role_policy_attachment.ssm_managed_instance' 'module.compute.aws_iam_role_policy_attachment.ssm_managed_instance'
terraform state mv 'aws_iam_instance_profile.ec2_profile' 'module.compute.aws_iam_instance_profile.ec2_profile'
terraform state mv 'aws_instance.app' 'module.compute.aws_instance.app'
terraform state mv 'aws_eip.app' 'module.compute.aws_eip.app'
```

### Verification

After running the state moves, confirm zero diff:

```bash
terraform -chdir=terraform/bootstrap plan
terraform -chdir=terraform/infrastructure plan
```

Both should report: **No changes. Your infrastructure matches the configuration.**
