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

data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# =============================================================================
# Networking Module
# =============================================================================

module "networking" {
  source = "../modules/networking"

  availability_zone          = data.aws_availability_zones.available.names[0]
  security_group_name        = "client-timesheet-app-sg"
  security_group_description = "Security group for Client Timesheet App"
  environment                = var.environment
  project                    = "client-timesheet-app"

  ingress_rules = [
    {
      description = "HTTP"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "HTTPS"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}

# =============================================================================
# Compute Module
# =============================================================================

module "compute" {
  source = "../modules/compute"

  ami_id             = data.aws_ami.amazon_linux_2023.id
  instance_type      = var.instance_type
  subnet_id          = module.networking.subnet_id
  security_group_ids = [module.networking.security_group_id]
  ecr_repository_arn = var.ecr_repository_arn

  instance_name         = "client-timesheet-app"
  iam_role_name         = "client-timesheet-ec2-role"
  instance_profile_name = "client-timesheet-ec2-profile"
  environment           = var.environment
  project               = "client-timesheet-app"

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region     = var.aws_region
    ecr_repository = var.ecr_repository_url
    app_port       = var.app_port
  }))
}
