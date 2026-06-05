variable "prefix" {
  description = "Resource name prefix"
  type        = string
  default     = "hybrid"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.200.0.0/16"
}

variable "subnet_cidrs" {
  description = "Subnet CIDRs (must be in different AZs)"
  type        = list(string)
  default     = ["10.200.1.0/24", "10.200.2.0/24"]
}

variable "availability_zones" {
  description = "Availability zones for the subnets"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "onprem_cidr" {
  description = "On-premises network CIDR"
  type        = string
  default     = "10.0.0.0/8"
}

variable "ad_domain_name" {
  description = "On-prem Active Directory domain name (e.g. corp.example.com)"
  type        = string
}

variable "dns_server_ips" {
  description = "IP addresses of on-prem DNS servers / domain controllers"
  type        = list(string)
}

variable "ad_connector_password" {
  description = "Password for the AD Connector service account"
  type        = string
  sensitive   = true
}

variable "ad_service_account" {
  description = "Service account username in on-prem AD (with delegated permissions)"
  type        = string
  default     = "svc-adconnector"
}

variable "ad_connector_size" {
  description = "Size of the AD Connector (Small or Large)"
  type        = string
  default     = "Small"

  validation {
    condition     = contains(["Small", "Large"], var.ad_connector_size)
    error_message = "AD Connector size must be Small or Large."
  }
}

variable "sns_alarm_topic_arns" {
  description = "SNS topic ARNs for CloudWatch alarms"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default = {
    Environment = "hybrid-identity"
    ManagedBy   = "terraform"
  }
}
