variable "aws_region" {
  description = "AWS region for resources"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g., production, staging)"
  type        = string
}

variable "project" {
  description = "Project name for resource tagging"
  type        = string
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB"
  type        = number
  default     = 20
}

variable "security_group_id" {
  description = "Security group ID to attach to the instance"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID to launch the instance in"
  type        = string
}

variable "iam_role_name" {
  description = "Name for the EC2 IAM role"
  type        = string
}

variable "instance_profile_name" {
  description = "Name for the EC2 instance profile"
  type        = string
}

variable "ecr_repository_arn" {
  description = "ECR repository ARN for IAM policy scoping"
  type        = string
}

variable "ecr_repository_url" {
  description = "ECR repository URL for the application"
  type        = string
}

variable "app_port" {
  description = "Application port"
  type        = number
  default     = 3001
}

variable "user_data_template_path" {
  description = "Path to the user data shell script template"
  type        = string
}
