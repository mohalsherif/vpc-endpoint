variable "env" {
  description = "Environment workspace (dev, prod, eg, sa)."
  type        = string
}

variable "region" {
  description = "AWS region. Must match the region of the upstream endpoint service (and therefore the loyalty ALB)."
  type        = string
}

variable "profile" {
  description = "AWS CLI profile of the client account (prepit-tools for the first iteration)."
  type        = string
}

variable "service_prefix" {
  description = "Short identifier used in resource names. Matches the SP root."
  type        = string
}

variable "private_zone_name" {
  description = "Name of the private hosted zone created in the client account, e.g. dev.prepit.app."
  type        = string
}

variable "friendly_record_name" {
  description = "FQDN inside the private zone that aliases the VPC endpoint, e.g. api-loyalty.dev.prepit.app."
  type        = string
}

variable "endpoint_service_port" {
  description = "Port the VPC endpoint exposes; must match the SP NLB listener port."
  type        = number
  default     = 443
}

variable "enable_test_ec2" {
  description = "When true, spins up a small EC2 in a public subnet whose user_data runs DNS lookups and curl tests against the friendly DNS and the raw VPCE DNS, so connectivity can be eyeballed via /var/log/cloud-init-output.log."
  type        = bool
  default     = true
}

variable "test_ec2_instance_type" {
  description = "Instance type for the optional test EC2."
  type        = string
  default     = "t3.micro"
}

variable "test_ec2_ssh_ingress_cidrs" {
  description = "CIDRs allowed to SSH to the test EC2 (default: open, suitable for short-lived dev validation only)."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "privatelink_endpoint_service_env" {
  type = string
}
