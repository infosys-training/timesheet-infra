data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_default_vpc" "default" {
  tags = {
    Name = "Default VPC"
  }
}

resource "aws_default_subnet" "default" {
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "Default Subnet"
  }
}

resource "aws_security_group" "app" {
  name        = "client-timesheet-app-sg"
  description = "Security group for Client Timesheet App"
  vpc_id      = aws_default_vpc.default.id

  # HTTP access for the application
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS access for the application
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # No SSH ingress needed - using SSM Session Manager instead
  # This is more secure as it:
  # - Doesn't require open ports
  # - Uses IAM for authentication
  # - Provides audit logging

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "client-timesheet-app-sg"
    Environment = var.environment
    Project     = var.project
  }
}
