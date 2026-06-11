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

module "test_ec2" {
  count  = var.enable_test_ec2 ? 1 : 0
  source = "../../modules/ec2"

  prefix                 = "${local.name_prefix}_pl_test"
  instance_type          = var.test_ec2_instance_type
  vpc_id                 = data.aws_vpc.default.id
  subnet_id              = data.aws_subnets.default.ids[0]
  allocate_eip           = true
  root_block_device_size = 8
  ssh_ingress_cidrs      = var.test_ec2_ssh_ingress_cidrs
  https_ingress_cidrs    = []
  http_ingress_cidrs     = []
  allow_all_ingress      = false
  tags                   = { env = var.env }

  user_data = <<-EOF
    #!/bin/bash
    set -x
    yum install -y bind-utils curl
    echo "=== resolving raw VPCE DNS ==="
    dig +short ${aws_vpc_endpoint.loyalty.dns_entry[0].dns_name}
    echo "=== resolving friendly DNS ==="
    dig +short ${var.friendly_record_name}
    echo "=== curl friendly DNS ==="
    curl -ksv --max-time 10 https://${var.friendly_record_name}/ || true
    echo "=== curl raw VPCE DNS ==="
    curl -ksv --max-time 10 https://${aws_vpc_endpoint.loyalty.dns_entry[0].dns_name}/ || true
  EOF
}
