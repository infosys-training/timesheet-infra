# Container Registry Module

Provisions an ECR repository with configurable image scanning, tag mutability, and lifecycle policies.

## Input Variables

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `repository_name` | `string` | — | Name of the ECR repository |
| `image_tag_mutability` | `string` | `"MUTABLE"` | Tag mutability setting for the repository |
| `scan_on_push` | `bool` | `true` | Enable image scanning on push |
| `force_delete` | `bool` | `false` | Allow force deletion of the repository |
| `lifecycle_max_image_count` | `number` | `10` | Maximum number of images to retain |
| `tags` | `map(string)` | `{}` | Additional tags to apply to resources |

## Outputs

| Name | Description |
|------|-------------|
| `repository_url` | ECR repository URL |
| `repository_arn` | ECR repository ARN |
| `repository_name` | ECR repository name |

## Usage Example

```hcl
module "container_registry" {
  source          = "../modules/container_registry"
  repository_name = "client-timesheet-app"
  force_delete    = true
  tags            = { Environment = "shared", Project = "client-timesheet-app" }
}
```
