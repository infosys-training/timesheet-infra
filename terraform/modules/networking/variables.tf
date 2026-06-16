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

variable "ingress_rules" {
  description = "List of ingress rules for the security group"
  type = list(object({
    description = string
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
  default = [
    {
      description = "HTTP"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "HTTPS"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}
