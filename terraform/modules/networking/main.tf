data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_default_vpc" "this" {
  tags = var.vpc_tags
}

resource "aws_default_subnet" "this" {
  availability_zone = data.aws_availability_zones.available.names[var.subnet_availability_zone_index]

  tags = var.subnet_tags
}

resource "aws_security_group" "this" {
  name        = var.security_group_name
  description = var.security_group_description
  vpc_id      = aws_default_vpc.this.id

  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      description = ingress.value.description
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    {
      Name = var.security_group_name
    },
    var.tags,
  )
}
