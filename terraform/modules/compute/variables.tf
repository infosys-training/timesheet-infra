variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "vpc_security_group_ids" {
  description = "List of security group IDs for the EC2 instance"
  type        = list(string)
}

variable "subnet_id" {
  description = "Subnet ID for the EC2 instance"
  type        = string
}

variable "user_data" {
  description = "Base64-encoded user data script for the EC2 instance"
  type        = string
  default     = null
}

variable "ecr_repository_arn" {
  description = "ECR repository ARN for IAM policy scoping"
  type        = string
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
  default     = "client-timesheet-app"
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

variable "root_volume_encrypted" {
  description = "Whether to encrypt the root EBS volume"
  type        = bool
  default     = true
}

variable "environment" {
  description = "Environment name (e.g. production, staging)"
  type        = string
}

variable "project" {
  description = "Project name for resource tagging"
  type        = string
}
