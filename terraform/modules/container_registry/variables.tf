variable "repository_name" {
  description = "Name of the ECR repository"
  type        = string
}

variable "repository_display_name" {
  description = "Display name for the ECR repository (used in tags)"
  type        = string
  default     = "Application ECR Repository"
}

variable "image_tag_mutability" {
  description = "Tag mutability setting for the repository (MUTABLE or IMMUTABLE)"
  type        = string
  default     = "MUTABLE"
}

variable "force_delete" {
  description = "Whether to allow force deletion of the repository (deletes all images)"
  type        = bool
  default     = false
}

variable "scan_on_push" {
  description = "Whether to enable image scanning on push"
  type        = bool
  default     = true
}

variable "max_image_count" {
  description = "Maximum number of images to retain before lifecycle policy expires old images"
  type        = number
  default     = 10
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
