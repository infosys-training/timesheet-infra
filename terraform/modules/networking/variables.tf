variable "security_group_name" {
  description = "Name of the application security group"
  type        = string
}

variable "security_group_description" {
  description = "Description of the application security group"
  type        = string
  default     = "Security group for application"
}

variable "environment" {
  description = "Environment name (e.g., production, staging)"
  type        = string
}

variable "project" {
  description = "Project name for resource tagging"
  type        = string
}
