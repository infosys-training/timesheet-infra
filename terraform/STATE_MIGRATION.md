# Terraform State Migration

After applying the module refactoring code changes, run the following `terraform state mv` commands **before** running `terraform plan`. This ensures Terraform recognizes the existing resources under their new module addresses without attempting to destroy and recreate them.

## Prerequisites

- Ensure you have appropriate AWS credentials configured
- Run `terraform init` in each root module directory first to discover the new module sources

## For `terraform/infrastructure/`

```bash
cd terraform/infrastructure
terraform init

terraform state mv 'data.aws_availability_zones.available' 'module.networking.data.aws_availability_zones.available'
terraform state mv 'aws_default_vpc.default' 'module.networking.aws_default_vpc.default'
terraform state mv 'aws_default_subnet.default' 'module.networking.aws_default_subnet.default'
terraform state mv 'aws_security_group.app' 'module.networking.aws_security_group.app'
terraform state mv 'data.aws_ami.amazon_linux_2023' 'module.compute.data.aws_ami.amazon_linux_2023'
terraform state mv 'aws_iam_role.ec2_role' 'module.compute.aws_iam_role.ec2_role'
terraform state mv 'aws_iam_role_policy.ecr_policy' 'module.compute.aws_iam_role_policy.ecr_policy'
terraform state mv 'aws_iam_role_policy_attachment.ssm_managed_instance' 'module.compute.aws_iam_role_policy_attachment.ssm_managed_instance'
terraform state mv 'aws_iam_instance_profile.ec2_profile' 'module.compute.aws_iam_instance_profile.ec2_profile'
terraform state mv 'aws_instance.app' 'module.compute.aws_instance.app'
terraform state mv 'aws_eip.app' 'module.compute.aws_eip.app'
```

## For `terraform/bootstrap/`

```bash
cd terraform/bootstrap
terraform init

terraform state mv 'aws_ecr_repository.app' 'module.container_registry.aws_ecr_repository.app'
terraform state mv 'aws_ecr_lifecycle_policy.app' 'module.container_registry.aws_ecr_lifecycle_policy.app'
```

## Verification

After running the state migration commands, verify with:

```bash
terraform plan
```

Expected output: **"No changes. Your infrastructure matches the configuration."**

If `terraform plan` shows any additions or destructions, do NOT apply — review the state migration commands and ensure all resources were moved correctly.
