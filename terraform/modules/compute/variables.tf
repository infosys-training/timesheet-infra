variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "subnet_id" {
  description = "Subnet ID for the EC2 instance"
  type        = string
}

variable "security_group_ids" {
  description = "List of security group IDs for the EC2 instance"
  type        = list(string)
}

variable "ecr_repository_arn" {
  description = "ARN of the ECR repository for IAM policy scoping"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "project" {
  description = "Project name for resource tagging"
  type        = string
  default     = "client-timesheet-app"
}

variable "role_name" {
  description = "Name of the IAM role for EC2"
  type        = string
  default     = "client-timesheet-ec2-role"
}

variable "instance_profile_name" {
  description = "Name of the IAM instance profile"
  type        = string
  default     = "client-timesheet-ec2-profile"
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
  default     = "client-timesheet-app"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB"
  type        = number
  default     = 20
}

variable "user_data" {
  description = "User data for the EC2 instance (base64-encoded)"
  type        = string
  default     = null
}
