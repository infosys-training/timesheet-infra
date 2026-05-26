# Container Registry Module

This module manages an AWS ECR (Elastic Container Registry) repository with image scanning and a lifecycle policy for automatic image cleanup.

## Resources Created

- `aws_ecr_repository` - ECR repository with configurable scanning and tag mutability
- `aws_ecr_lifecycle_policy` - Lifecycle policy to automatically expire old images

## Usage

```hcl
module "container_registry" {
  source = "../../modules/container_registry"

  repository_name      = "my-app"
  image_tag_mutability = "MUTABLE"
  scan_on_push         = true
  force_delete         = false
  max_image_count      = 10

  tags = {
    Environment = "production"
    Project     = "my-app"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| repository_name | Name of the ECR repository | `string` | - | yes |
| image_tag_mutability | Tag mutability setting (MUTABLE or IMMUTABLE) | `string` | `"MUTABLE"` | no |
| scan_on_push | Whether to scan images on push | `bool` | `true` | no |
| force_delete | Allow force deletion of the repository | `bool` | `false` | no |
| max_image_count | Maximum number of images to retain | `number` | `10` | no |
| tags | Tags to apply to the ECR repository | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| repository_url | URL of the ECR repository |
| repository_arn | ARN of the ECR repository |
| repository_name | Name of the ECR repository |
