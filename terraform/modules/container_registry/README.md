# Container Registry Module

Provisions an AWS ECR repository with image scanning and a lifecycle policy to manage image retention.

## Resources Created

- **ECR Repository** (`aws_ecr_repository`) - Container image repository with configurable tag mutability and scanning.
- **ECR Lifecycle Policy** (`aws_ecr_lifecycle_policy`) - Automatically expires images beyond the configured retention count.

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
    ManagedBy   = "terraform-bootstrap"
  }
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `repository_name` | Name of the ECR repository | `string` | n/a |
| `image_tag_mutability` | Tag mutability setting (MUTABLE or IMMUTABLE) | `string` | `"MUTABLE"` |
| `force_delete` | Allow force deletion of the repository | `bool` | `false` |
| `scan_on_push` | Whether images are scanned on push | `bool` | `true` |
| `max_image_count` | Maximum number of images to retain | `number` | `10` |
| `tags` | Tags to apply to the ECR repository | `map(string)` | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| `repository_url` | URL of the ECR repository |
| `repository_arn` | ARN of the ECR repository |
| `repository_name` | Name of the ECR repository |
