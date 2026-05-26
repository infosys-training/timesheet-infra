variable "vpc_name" {
  description = "Name tag for the default VPC"
  type        = string
  default     = "Default VPC"
}

variable "subnet_name" {
  description = "Name tag for the default subnet"
  type        = string
  default     = "Default Subnet"
}

variable "availability_zone" {
  description = "Availability zone for the default subnet"
  type        = string
}

variable "security_group_name" {
  description = "Name for the security group"
  type        = string
}

variable "security_group_description" {
  description = "Description for the security group"
  type        = string
  default     = "Managed security group"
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
  default = []
}

variable "environment" {
  description = "Environment name for tagging"
  type        = string
  default     = "production"
}

variable "project" {
  description = "Project name for tagging"
  type        = string
  default     = "client-timesheet-app"
}
