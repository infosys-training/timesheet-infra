# Container Registry Module

This module creates an AWS ECR (Elastic Container Registry) repository with image scanning and a lifecycle policy to automatically expire old images.

## Resources Created

- **ECR Repository** (`aws_ecr_repository`) — Container image registry with configurable tag mutability and scan-on-push.
- **ECR Lifecycle Policy** (`aws_ecr_lifecycle_policy`) — Automatically expires images beyond a configurable threshold.

## Usage

```hcl
module "container_registry" {
  source = "../modules/container_registry"

  repository_name         = "client-timesheet-app"
  repository_display_name = "Client Timesheet App ECR"
  image_tag_mutability    = "MUTABLE"
  force_delete            = true
  scan_on_push            = true
  max_image_count         = 10

  tags = {
    Environment = "shared"
    Project     = "client-timesheet-app"
    ManagedBy   = "terraform-bootstrap"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `repository_name` | Name of the ECR repository | `string` | — | yes |
| `repository_display_name` | Display name for the ECR repository (used in tags) | `string` | `"Application ECR Repository"` | no |
| `image_tag_mutability` | Tag mutability setting (MUTABLE or IMMUTABLE) | `string` | `"MUTABLE"` | no |
| `force_delete` | Whether to allow force deletion of the repository | `bool` | `false` | no |
| `scan_on_push` | Whether to enable image scanning on push | `bool` | `true` | no |
| `max_image_count` | Maximum number of images to retain | `number` | `10` | no |
| `tags` | Tags to apply to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `repository_url` | URL of the ECR repository |
| `repository_arn` | ARN of the ECR repository |
| `repository_name` | Name of the ECR repository |
| `registry_id` | Registry ID where the repository was created |
