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

data "aws_caller_identity" "current" {}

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

  # No SSH ingress needed - using SSM Session Manager instead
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

  ami_id                 = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [module.networking.security_group_id]
  subnet_id              = module.networking.subnet_id
  ecr_repository_arn     = var.ecr_repository_arn
  iam_role_name          = "client-timesheet-ec2-role"
  instance_profile_name  = "client-timesheet-ec2-profile"
  instance_name          = "client-timesheet-app"
  eip_name               = "client-timesheet-app-eip"
  environment            = var.environment
  project                = "client-timesheet-app"

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region     = var.aws_region
    ecr_repository = var.ecr_repository_url
    app_port       = var.app_port
  }))
}

# =============================================================================
# Moved Blocks (ensure terraform plan shows no changes after refactoring)
# =============================================================================

moved {
  from = aws_default_vpc.default
  to   = module.networking.aws_default_vpc.default
}

moved {
  from = aws_default_subnet.default
  to   = module.networking.aws_default_subnet.default
}

moved {
  from = aws_security_group.app
  to   = module.networking.aws_security_group.app
}

moved {
  from = aws_iam_role.ec2_role
  to   = module.compute.aws_iam_role.ec2_role
}

moved {
  from = aws_iam_role_policy.ecr_policy
  to   = module.compute.aws_iam_role_policy.ecr_policy
}

moved {
  from = aws_iam_role_policy_attachment.ssm_managed_instance
  to   = module.compute.aws_iam_role_policy_attachment.ssm_managed_instance
}

moved {
  from = aws_iam_instance_profile.ec2_profile
  to   = module.compute.aws_iam_instance_profile.ec2_profile
}

moved {
  from = aws_instance.app
  to   = module.compute.aws_instance.app
}

moved {
  from = aws_eip.app
  to   = module.compute.aws_eip.app
}
