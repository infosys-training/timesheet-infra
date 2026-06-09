variable "availability_zone" {
  description = "Availability zone for the default subnet"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g. production, staging)"
  type        = string
}

variable "project" {
  description = "Project name for resource tagging"
  type        = string
  default     = "client-timesheet-app"
}

variable "security_group_name" {
  description = "Name of the application security group"
  type        = string
  default     = "client-timesheet-app-sg"
}

variable "security_group_description" {
  description = "Description of the application security group"
  type        = string
  default     = "Security group for Client Timesheet App"
}
