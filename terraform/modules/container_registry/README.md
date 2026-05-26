# Container Registry Module

Manages an AWS ECR repository with image scanning and lifecycle policies for automatic image cleanup.

## Resources Created

| Resource | Description |
|----------|-------------|
| `aws_ecr_repository` | ECR repository for storing Docker images |
| `aws_ecr_lifecycle_policy` | Lifecycle policy to limit the number of stored images |

## Usage

```hcl
module "container_registry" {
  source = "../modules/container_registry"

  repository_name      = "client-timesheet-app"
  image_tag_mutability = "MUTABLE"
  scan_on_push         = true
  force_delete         = false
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
| `repository_name` | Name of the ECR repository | `string` | - | yes |
| `image_tag_mutability` | Tag mutability setting (MUTABLE or IMMUTABLE) | `string` | `"MUTABLE"` | no |
| `scan_on_push` | Enable image scanning on push | `bool` | `true` | no |
| `force_delete` | Allow deletion of the repository even if it contains images | `bool` | `false` | no |
| `max_image_count` | Maximum number of images to retain | `number` | `10` | no |
| `tags` | Tags to apply to the ECR repository | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `repository_url` | URL of the ECR repository |
| `repository_arn` | ARN of the ECR repository |
| `repository_name` | Name of the ECR repository |
| `registry_id` | Registry ID where the repository was created |
