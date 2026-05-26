variable "repository_name" {
  description = "Name of the ECR repository"
  type        = string
}

variable "image_tag_mutability" {
  description = "Tag mutability setting for the repository (MUTABLE or IMMUTABLE)"
  type        = string
  default     = "MUTABLE"
}

variable "scan_on_push" {
  description = "Whether to scan images on push"
  type        = bool
  default     = true
}

variable "force_delete" {
  description = "Whether to allow force deletion of the repository"
  type        = bool
  default     = false
}

variable "lifecycle_max_image_count" {
  description = "Maximum number of images to retain before expiring old ones"
  type        = number
  default     = 10
}

variable "tags" {
  description = "Tags to apply to the ECR repository"
  type        = map(string)
  default     = {}
}
