locals {
  name_prefix           = "${var.service_prefix}-${var.env}"
  endpoint_service_name = data.terraform_remote_state.privatelink_sp.outputs.endpoint_service_name
}
