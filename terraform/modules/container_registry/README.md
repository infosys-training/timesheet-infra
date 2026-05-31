# Container Registry Module

Manages an ECR repository with image scanning and lifecycle policies.

## Usage

```hcl
module "container_registry" {
  source = "../modules/container_registry"

  repository_name         = "my-app"
  repository_display_name = "My App ECR"
  force_delete            = false
  max_image_count         = 10

  tags = {
    Environment = "production"
    Project     = "my-app"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `repository_name` | Name of the ECR repository | `string` | n/a | yes |
| `repository_display_name` | Display name (used in Name tag) | `string` | `"ECR Repository"` | no |
| `image_tag_mutability` | Tag mutability setting (MUTABLE or IMMUTABLE) | `string` | `"MUTABLE"` | no |
| `force_delete` | Whether to allow force deletion | `bool` | `false` | no |
| `scan_on_push` | Whether to scan images on push | `bool` | `true` | no |
| `max_image_count` | Maximum number of images to keep | `number` | `10` | no |
| `tags` | Additional tags to apply | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `repository_url` | URL of the ECR repository |
| `repository_arn` | ARN of the ECR repository |
| `repository_name` | Name of the ECR repository |
