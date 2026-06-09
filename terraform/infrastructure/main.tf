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

# =============================================================================
# Networking Module
# =============================================================================

module "networking" {
  source = "../modules/networking"

  security_group_name        = "client-timesheet-app-sg"
  security_group_description = "Security group for Client Timesheet App"
  environment                = var.environment
  project                    = "client-timesheet-app"
}

# =============================================================================
# Compute Module
# =============================================================================

module "compute" {
  source = "../modules/compute"

  aws_region              = var.aws_region
  environment             = var.environment
  project                 = "client-timesheet-app"
  instance_name           = "client-timesheet-app"
  instance_type           = var.instance_type
  security_group_id       = module.networking.security_group_id
  subnet_id               = module.networking.subnet_id
  iam_role_name           = "client-timesheet-ec2-role"
  instance_profile_name   = "client-timesheet-ec2-profile"
  ecr_repository_arn      = var.ecr_repository_arn
  ecr_repository_url      = var.ecr_repository_url
  app_port                = var.app_port
  user_data_template_path = "${path.module}/user_data.sh"
}

# =============================================================================
# Moved blocks — map old root-level addresses to child module addresses
# so that `terraform plan` shows no changes after refactoring.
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
