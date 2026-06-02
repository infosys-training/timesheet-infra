# Container Registry Module

Creates an ECR repository with image scanning and a lifecycle policy to limit stored images.

## Resources Created

| Resource | Description |
|----------|-------------|
| `aws_ecr_repository` | ECR repository with configurable scanning and tag mutability |
| `aws_ecr_lifecycle_policy` | Lifecycle policy that expires images beyond a configurable count |

## Usage

```hcl
module "container_registry" {
  source = "../../modules/container_registry"

  repository_name      = "my-app"
  image_tag_mutability = "MUTABLE"
  force_delete         = false
  scan_on_push         = true
  max_image_count      = 10

  tags = {
    Environment = "production"
    Project     = "my-app"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `repository_name` | Name of the ECR repository | `string` | — | yes |
| `image_tag_mutability` | Tag mutability (`MUTABLE` or `IMMUTABLE`) | `string` | `"MUTABLE"` | no |
| `force_delete` | Force-delete repository on destroy | `bool` | `false` | no |
| `scan_on_push` | Enable image scanning on push | `bool` | `true` | no |
| `max_image_count` | Max images retained by lifecycle policy | `number` | `10` | no |
| `tags` | Tags for the ECR repository | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `repository_url` | URL of the ECR repository |
| `repository_arn` | ARN of the ECR repository |
| `repository_name` | Name of the ECR repository |
| `registry_id` | Registry ID where the repository was created |
