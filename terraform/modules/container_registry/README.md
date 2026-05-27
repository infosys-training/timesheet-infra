# Container Registry Module

Manages an ECR repository with image scanning and a lifecycle policy for automatic image cleanup.

## Resources Created

- `aws_ecr_repository` - ECR repository with configurable scanning and tag mutability
- `aws_ecr_lifecycle_policy` - Lifecycle policy that expires old images beyond a configurable threshold

## Usage

```hcl
module "container_registry" {
  source = "../../modules/container_registry"

  repository_name      = "my-app"
  image_tag_mutability = "MUTABLE"
  force_delete         = true
  scan_on_push         = true
  max_image_count      = 10

  tags = {
    Environment = "shared"
    Project     = "my-app"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `repository_name` | Name of the ECR repository | `string` | n/a | yes |
| `image_tag_mutability` | Tag mutability setting (MUTABLE or IMMUTABLE) | `string` | `"MUTABLE"` | no |
| `force_delete` | Allow force deletion even if the repository contains images | `bool` | `false` | no |
| `scan_on_push` | Whether images are scanned on push | `bool` | `true` | no |
| `max_image_count` | Maximum number of images to retain | `number` | `10` | no |
| `tags` | Tags to apply to the ECR repository | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `repository_url` | URL of the ECR repository |
| `repository_arn` | ARN of the ECR repository |
| `repository_name` | Name of the ECR repository |
