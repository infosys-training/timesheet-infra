variable "repository_name" {
  description = "Name of the ECR repository"
  type        = string
}

variable "repository_display_name" {
  description = "Display name for the ECR repository (used in Name tag)"
  type        = string
  default     = "Client Timesheet App ECR"
}

variable "image_tag_mutability" {
  description = "Tag mutability setting for the repository (MUTABLE or IMMUTABLE)"
  type        = string
  default     = "MUTABLE"
}

variable "force_delete" {
  description = "Whether to allow force deletion of the repository (including all images)"
  type        = bool
  default     = false
}

variable "scan_on_push" {
  description = "Whether to scan images on push"
  type        = bool
  default     = true
}

variable "max_image_count" {
  description = "Maximum number of images to retain (older images are expired)"
  type        = number
  default     = 10
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
