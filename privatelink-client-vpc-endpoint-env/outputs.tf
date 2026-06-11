output "vpc_endpoint_id" {
  description = "Client-side interface VPC endpoint ID."
  value       = aws_vpc_endpoint.loyalty.id
}

output "vpc_endpoint_dns_name" {
  description = "Raw VPC endpoint DNS the friendly record points at."
  value       = aws_vpc_endpoint.loyalty.dns_entry[0].dns_name
}

output "friendly_record_fqdn" {
  description = "Private DNS name that clients should call."
  value       = aws_route53_record.friendly.fqdn
}

output "private_zone_id" {
  description = "Private hosted zone ID."
  value       = aws_route53_zone.private.zone_id
}

output "test_ec2_public_ip" {
  description = "Public IP of the test EC2 (null when disabled)."
  value       = var.enable_test_ec2 ? module.test_ec2[0].eip : null
}
