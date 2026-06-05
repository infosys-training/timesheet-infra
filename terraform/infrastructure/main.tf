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
# Networking
# =============================================================================

module "networking" {
  source = "../modules/networking"

  security_group_name        = "client-timesheet-app-sg"
  security_group_description = "Security group for Client Timesheet App"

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
    },
  ]

  tags = {
    Environment = var.environment
    Project     = "client-timesheet-app"
  }
}

# =============================================================================
# Compute
# =============================================================================

module "compute" {
  source = "../modules/compute"

  instance_name          = "client-timesheet-app"
  instance_type          = var.instance_type
  vpc_security_group_ids = [module.networking.security_group_id]
  subnet_id              = module.networking.subnet_id
  iam_role_name          = "client-timesheet-ec2-role"
  instance_profile_name  = "client-timesheet-ec2-profile"
  ecr_repository_arn     = var.ecr_repository_arn

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region     = var.aws_region
    ecr_repository = var.ecr_repository_url
    app_port       = var.app_port
  }))

  tags = {
    Environment = var.environment
    Project     = "client-timesheet-app"
  }
}

# =============================================================================
# State migration — moved blocks ensure `terraform plan` shows no changes
# =============================================================================

# Networking
moved {
  from = aws_default_vpc.default
  to   = module.networking.aws_default_vpc.this
}

moved {
  from = aws_default_subnet.default
  to   = module.networking.aws_default_subnet.this
}

moved {
  from = aws_security_group.app
  to   = module.networking.aws_security_group.this
}

# Compute
moved {
  from = aws_iam_role.ec2_role
  to   = module.compute.aws_iam_role.this
}

moved {
  from = aws_iam_role_policy.ecr_policy
  to   = module.compute.aws_iam_role_policy.ecr_access
}

moved {
  from = aws_iam_role_policy_attachment.ssm_managed_instance
  to   = module.compute.aws_iam_role_policy_attachment.ssm
}

moved {
  from = aws_iam_instance_profile.ec2_profile
  to   = module.compute.aws_iam_instance_profile.this
}

moved {
  from = aws_instance.app
  to   = module.compute.aws_instance.this
}

moved {
  from = aws_eip.app
  to   = module.compute.aws_eip.this
}
