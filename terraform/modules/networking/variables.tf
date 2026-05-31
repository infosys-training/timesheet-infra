variable "availability_zone" {
  description = "Availability zone for the default subnet"
  type        = string
}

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

variable "security_group_name" {
  description = "Name of the security group"
  type        = string
}

variable "security_group_description" {
  description = "Description of the security group"
  type        = string
  default     = "Managed by Terraform"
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

variable "egress_rules" {
  description = "List of egress rules for the security group"
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
  default = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}

variable "environment" {
  description = "Environment name (e.g. production, staging)"
  type        = string
}

variable "project" {
  description = "Project name for resource tagging"
  type        = string
}
