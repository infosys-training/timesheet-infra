# Container Registry Module

Creates an ECR repository with image scanning and a lifecycle policy to
automatically expire old images.

## Resources Created

- `aws_ecr_repository` — ECR repository with configurable scanning and tag mutability
- `aws_ecr_lifecycle_policy` — Lifecycle rule that expires images beyond a configurable count

## Usage

```hcl
module "container_registry" {
  source = "../../modules/container-registry"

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
|------|-------------|------|---------|----------|
| `repository_name` | Name of the ECR repository | `string` | — | **yes** |
| `image_tag_mutability` | Tag mutability setting (`MUTABLE` or `IMMUTABLE`) | `string` | `"MUTABLE"` | no |
| `force_delete` | Allow force-deleting the repository even if it contains images | `bool` | `false` | no |
| `scan_on_push` | Scan images after push | `bool` | `true` | no |
| `max_image_count` | Maximum images to retain before expiring old ones | `number` | `10` | no |
| `tags` | Additional tags to apply to the repository | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `repository_url` | URL of the ECR repository |
| `repository_arn` | ARN of the ECR repository |
| `repository_name` | Name of the ECR repository |
