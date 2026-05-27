# Container Registry Module

Creates an ECR repository with image scanning and a lifecycle policy for automatic image cleanup.

## Resources

- `aws_ecr_repository` — ECR repository with configurable tag mutability and scanning
- `aws_ecr_lifecycle_policy` — Lifecycle policy to expire old images beyond a retention limit

## Usage

```hcl
module "container_registry" {
  source = "../modules/container_registry"

  repository_name      = "my-app"
  image_tag_mutability = "MUTABLE"
  force_delete         = false
  scan_on_push         = true
  max_image_count      = 10

  tags = {
    Environment = "production"
    Project     = "my-app"
    Name        = "My App ECR"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `repository_name` | Name of the ECR repository | `string` | — | yes |
| `image_tag_mutability` | Image tag mutability (`MUTABLE` or `IMMUTABLE`) | `string` | `"MUTABLE"` | no |
| `force_delete` | Allow force deletion even if images exist | `bool` | `false` | no |
| `scan_on_push` | Enable image scanning on push | `bool` | `true` | no |
| `max_image_count` | Maximum number of images to retain | `number` | `10` | no |
| `tags` | Tags to apply to the ECR repository | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `repository_url` | URL of the ECR repository |
| `repository_name` | Name of the ECR repository |
| `repository_arn` | ARN of the ECR repository |
