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

variable "vpc_security_group_ids" {
  description = "List of security group IDs to attach to the instance"
  type        = list(string)
}

variable "user_data" {
  description = "Base64-encoded user data script for instance initialization"
  type        = string
  default     = null
}

variable "ecr_repository_arn" {
  description = "ECR repository ARN for IAM policy scoping (EC2 pull access)"
  type        = string
}

variable "root_volume_size" {
  description = "Size of the root EBS volume in GB"
  type        = number
  default     = 20
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
}

variable "eip_name" {
  description = "Name tag for the Elastic IP"
  type        = string
}

variable "iam_role_name" {
  description = "Name for the EC2 IAM role"
  type        = string
}

variable "instance_profile_name" {
  description = "Name for the IAM instance profile"
  type        = string
}

variable "environment" {
  description = "Environment name for resource tagging"
  type        = string
  default     = "production"
}

variable "project" {
  description = "Project name for resource tagging"
  type        = string
  default     = "client-timesheet-app"
}
