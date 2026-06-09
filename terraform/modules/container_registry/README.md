# Container Registry Module

Manages the ECR repository and lifecycle policies for the Client Timesheet application container images.

## Resources Created

- `aws_ecr_repository` - Elastic Container Registry repository with image scanning
- `aws_ecr_lifecycle_policy` - Lifecycle policy to expire old images beyond a configurable threshold

## Usage

```hcl
module "container_registry" {
  source = "../modules/container_registry"

  repository_name = "client-timesheet-app"
  force_delete    = true
  scan_on_push    = true
  max_image_count = 10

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
| `repository_name` | Name of the ECR repository | `string` | n/a | yes |
| `repository_display_name` | Display name for the ECR repository (used in Name tag) | `string` | `"Client Timesheet App ECR"` | no |
| `image_tag_mutability` | Tag mutability setting (MUTABLE or IMMUTABLE) | `string` | `"MUTABLE"` | no |
| `force_delete` | Whether to allow force deletion of the repository | `bool` | `false` | no |
| `scan_on_push` | Whether to scan images on push | `bool` | `true` | no |
| `max_image_count` | Maximum number of images to retain | `number` | `10` | no |
| `tags` | Tags to apply to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `repository_url` | URL of the ECR repository |
| `repository_arn` | ARN of the ECR repository |
| `repository_name` | Name of the ECR repository |
| `registry_id` | Registry ID where the repository was created |
