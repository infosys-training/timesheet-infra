terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "client-timesheet-terraform-state-599083837640"
    key            = "infrastructure/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "client-timesheet-terraform-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region
}

# =============================================================================
# Networking (VPC, Subnets, Security Groups)
# =============================================================================

module "networking" {
  source = "../modules/networking"

  environment = var.environment
}

# =============================================================================
# Compute (EC2 Instance, IAM Roles, Elastic IP)
# =============================================================================

module "compute" {
  source = "../modules/compute"

  instance_type      = var.instance_type
  subnet_id          = module.networking.subnet_id
  security_group_ids = [module.networking.security_group_id]
  ecr_repository_arn = var.ecr_repository_arn
  environment        = var.environment

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region     = var.aws_region
    ecr_repository = var.ecr_repository_url
    app_port       = var.app_port
  }))
}
