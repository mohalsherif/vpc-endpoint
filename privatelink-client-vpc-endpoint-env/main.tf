resource "aws_security_group" "vpce" {
  name        = "${local.name_prefix}-vpce-sg"
  description = "Allow inbound TLS to the loyalty VPC interface endpoint from inside the client VPC."
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = var.endpoint_service_port
    to_port     = var.endpoint_service_port
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.default.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_vpc_endpoint" "loyalty" {
  vpc_id              = data.aws_vpc.default.id
  service_name        = local.endpoint_service_name
  vpc_endpoint_type   = "Interface"
  subnet_ids          = data.aws_subnets.default.ids
  security_group_ids  = [aws_security_group.vpce.id]
  private_dns_enabled = false
}

resource "aws_route53_zone" "private" {
  name = var.private_zone_name

  vpc {
    vpc_id = data.aws_vpc.default.id
  }
}

resource "aws_route53_record" "friendly" {
  zone_id = aws_route53_zone.private.zone_id
  name    = var.friendly_record_name
  type    = "CNAME"
  ttl     = 60
  records = [aws_vpc_endpoint.loyalty.dns_entry[0].dns_name]
}

