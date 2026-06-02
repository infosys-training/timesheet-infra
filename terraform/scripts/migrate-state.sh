#!/usr/bin/env bash
# =============================================================================
# State Migration Script
# =============================================================================
# Run this script ONCE after merging the module refactor to move existing
# Terraform state entries to their new module-scoped addresses.
#
# After running these commands, `terraform plan` should show no changes.
#
# Prerequisites:
#   - AWS credentials configured (the state backend is in S3)
#   - terraform init has been run in each stack directory
#
# Usage:
#   cd terraform/
#   bash scripts/migrate-state.sh
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_ROOT="$(dirname "$SCRIPT_DIR")"

echo "=== Migrating infrastructure stack state ==="
cd "$TF_ROOT/infrastructure"
terraform init -input=false

terraform state mv 'aws_default_vpc.default'                              'module.networking.aws_default_vpc.this'
terraform state mv 'aws_default_subnet.default'                           'module.networking.aws_default_subnet.this'
terraform state mv 'aws_security_group.app'                               'module.networking.aws_security_group.this'
terraform state mv 'aws_iam_role.ec2_role'                                'module.compute.aws_iam_role.this'
terraform state mv 'aws_iam_role_policy.ecr_policy'                       'module.compute.aws_iam_role_policy.ecr_access'
terraform state mv 'aws_iam_role_policy_attachment.ssm_managed_instance'  'module.compute.aws_iam_role_policy_attachment.ssm_managed_instance'
terraform state mv 'aws_iam_instance_profile.ec2_profile'                 'module.compute.aws_iam_instance_profile.this'
terraform state mv 'aws_instance.app'                                     'module.compute.aws_instance.this'
terraform state mv 'aws_eip.app'                                          'module.compute.aws_eip.this'

echo ""
echo "=== Migrating bootstrap stack state ==="
cd "$TF_ROOT/bootstrap"
terraform init -input=false

terraform state mv 'aws_ecr_repository.app'       'module.container_registry.aws_ecr_repository.this'
terraform state mv 'aws_ecr_lifecycle_policy.app'  'module.container_registry.aws_ecr_lifecycle_policy.this'

echo ""
echo "=== State migration complete ==="
echo "Run 'terraform plan' in each stack to verify no changes."
