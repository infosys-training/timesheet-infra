variable "vpc_tags" {
  description = "Tags to apply to the default VPC"
  type        = map(string)
  default = {
    Name = "Default VPC"
  }
}

variable "subnet_availability_zone_index" {
  description = "Index into the list of available AZs for the default subnet"
  type        = number
  default     = 0
}

variable "subnet_tags" {
  description = "Tags to apply to the default subnet"
  type        = map(string)
  default = {
    Name = "Default Subnet"
  }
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

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}
