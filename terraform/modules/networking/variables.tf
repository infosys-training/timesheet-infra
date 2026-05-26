variable "environment" {
  description = "Environment name (e.g. production, staging)"
  type        = string
  default     = "production"
}

variable "project_name" {
  description = "Project name for resource tagging"
  type        = string
  default     = "client-timesheet-app"
}

variable "security_group_name" {
  description = "Name for the application security group"
  type        = string
  default     = "client-timesheet-app-sg"
}

variable "security_group_description" {
  description = "Description for the application security group"
  type        = string
  default     = "Security group for Client Timesheet App"
}
