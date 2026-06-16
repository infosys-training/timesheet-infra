# Container Registry Module

Manages an ECR repository with image scanning and lifecycle policies.

## Resources Created

- **ECR Repository** — Container image registry with configurable scanning and tag mutability
- **ECR Lifecycle Policy** — Automatically expires old images beyond a configurable threshold

## Usage

```hcl
module "container_registry" {
  source = "../modules/container_registry"

  repository_name         = "my-app"
  repository_display_name = "My App ECR"
  image_tag_mutability    = "MUTABLE"
  scan_on_push            = true
  force_delete            = true
  max_image_count         = 10

  tags = {
    Environment = "shared"
    Project     = "my-app"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `repository_name` | ECR repository name | `string` | `"client-timesheet-app"` |
| `repository_display_name` | Display name (Name tag) | `string` | `"Client Timesheet App ECR"` |
| `image_tag_mutability` | Tag mutability (MUTABLE/IMMUTABLE) | `string` | `"MUTABLE"` |
| `force_delete` | Allow force deletion | `bool` | `true` |
| `scan_on_push` | Enable scan on push | `bool` | `true` |
| `max_image_count` | Max images to keep | `number` | `10` |
| `tags` | Tags for all resources | `map(string)` | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| `repository_url` | ECR repository URL |
| `repository_arn` | ECR repository ARN |
| `repository_name` | ECR repository name |
