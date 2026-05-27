variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name (e.g., production, staging)"
  type        = string
  default     = "production"
}

variable "project" {
  description = "Project name for resource tagging"
  type        = string
  default     = "client-timesheet-app"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
  default     = "client-timesheet-app"
}

variable "root_volume_size" {
  description = "Size of the root EBS volume in GB"
  type        = number
  default     = 20
}

variable "iam_role_name" {
  description = "Name for the EC2 IAM role"
  type        = string
  default     = "client-timesheet-ec2-role"
}

variable "instance_profile_name" {
  description = "Name for the EC2 instance profile"
  type        = string
  default     = "client-timesheet-ec2-profile"
}

variable "security_group_id" {
  description = "Security group ID to attach to the EC2 instance"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID where the EC2 instance will be launched"
  type        = string
}

variable "ecr_repository_url" {
  description = "ECR repository URL for the application"
  type        = string
}

variable "ecr_repository_arn" {
  description = "ECR repository ARN for IAM policy scoping"
  type        = string
}

variable "app_port" {
  description = "Application port"
  type        = number
  default     = 3001
}

variable "user_data_template_path" {
  description = "Path to the user_data.sh template file"
  type        = string
}
