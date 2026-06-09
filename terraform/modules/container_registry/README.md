# Container Registry Module

Creates an ECR repository with image scanning and a lifecycle policy to limit stored images.

## Resources Created

- `aws_ecr_repository` — ECR repository with configurable tag mutability and scan-on-push
- `aws_ecr_lifecycle_policy` — Lifecycle rule that expires images beyond a configurable count

## Usage

```hcl
module "container_registry" {
  source = "../modules/container_registry"

  repository_name         = "my-app"
  repository_display_name = "My App ECR"
  image_tag_mutability    = "MUTABLE"
  force_delete            = true
  scan_on_push            = true
  max_image_count         = 10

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
| `repository_name` | Name of the ECR repository | `string` | — | yes |
| `repository_display_name` | Display name (used in Name tag) | `string` | — | yes |
| `image_tag_mutability` | Tag mutability (MUTABLE or IMMUTABLE) | `string` | `"MUTABLE"` | no |
| `force_delete` | Allow deletion even with images present | `bool` | `false` | no |
| `scan_on_push` | Enable image scanning on push | `bool` | `true` | no |
| `max_image_count` | Max images to retain before expiration | `number` | `10` | no |
| `tags` | Tags to apply to resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `repository_url` | URL of the ECR repository |
| `repository_arn` | ARN of the ECR repository |
| `repository_name` | Name of the ECR repository |
| `registry_id` | Registry ID where the repository was created |
