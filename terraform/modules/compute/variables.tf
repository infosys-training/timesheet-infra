variable "environment" {
  description = "Environment name (e.g. production, staging)"
  type        = string
}

variable "project" {
  description = "Project name for resource tagging"
  type        = string
  default     = "client-timesheet-app"
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
  default     = "client-timesheet-app"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "subnet_id" {
  description = "Subnet ID to launch the instance in"
  type        = string
}

variable "vpc_security_group_ids" {
  description = "List of security group IDs to attach to the instance"
  type        = list(string)
}

variable "iam_role_name" {
  description = "Name of the IAM role for the EC2 instance"
  type        = string
  default     = "client-timesheet-ec2-role"
}

variable "instance_profile_name" {
  description = "Name of the IAM instance profile"
  type        = string
  default     = "client-timesheet-ec2-profile"
}

variable "ecr_repository_arn" {
  description = "ARN of the ECR repository for IAM policy scoping"
  type        = string
}

variable "ecr_repository_url" {
  description = "ECR repository URL for the application"
  type        = string
}

variable "aws_region" {
  description = "AWS region (used in user_data template)"
  type        = string
  default     = "us-east-1"
}

variable "app_port" {
  description = "Application port"
  type        = number
  default     = 3001
}

variable "user_data" {
  description = "Base64-encoded user data script for instance initialization"
  type        = string
  default     = ""
}

variable "root_volume_size" {
  description = "Size of the root EBS volume in GB"
  type        = number
  default     = 20
}

variable "root_volume_type" {
  description = "Type of the root EBS volume"
  type        = string
  default     = "gp3"
}
