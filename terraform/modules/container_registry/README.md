# Container Registry Module

This module manages an AWS ECR repository with an image lifecycle policy.

## Resources Created

- `aws_ecr_repository` - ECR repository for storing Docker images.
- `aws_ecr_lifecycle_policy` - Lifecycle policy to expire old images and control repository size.

## Usage

```hcl
module "container_registry" {
  source = "../modules/container_registry"

  repository_name      = "client-timesheet-app"
  image_tag_mutability = "MUTABLE"
  force_delete         = true
  scan_on_push         = true
  max_image_count      = 10

  tags = {
    Environment = "shared"
    Project     = "client-timesheet-app"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `repository_name` | Name of the ECR repository | `string` | — | yes |
| `image_tag_mutability` | Tag mutability setting (MUTABLE or IMMUTABLE) | `string` | `"MUTABLE"` | no |
| `force_delete` | Allow force-deletion of the repository | `bool` | `false` | no |
| `scan_on_push` | Enable image scanning on push | `bool` | `true` | no |
| `max_image_count` | Maximum number of images to retain | `number` | `10` | no |
| `tags` | Tags to apply to the ECR repository | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `repository_url` | URL of the ECR repository |
| `repository_arn` | ARN of the ECR repository |
| `repository_name` | Name of the ECR repository |
| `registry_id` | The registry ID where the repository was created |
