resource "google_network_security_gateway_security_policy" "this" {
  project     = var.project_id
  name        = "${var.name}-policy"
  location    = var.region
  description = var.policy_description
}

resource "google_network_security_gateway_security_policy_rule" "rules" {
  for_each = var.rules

  project                 = var.project_id
  name                    = each.key
  location                = var.region
  gateway_security_policy = google_network_security_gateway_security_policy.this.name
  enabled                 = each.value.enabled
  priority                = each.value.priority
  description             = each.value.description
  session_matcher         = each.value.session_matcher
  application_matcher     = each.value.application_matcher
  basic_profile           = each.value.basic_profile
  tls_inspection_enabled  = each.value.tls_inspection_enabled
}

resource "google_network_services_gateway" "this" {
  project                              = var.project_id
  name                                 = var.name
  location                             = var.region
  description                          = var.gateway_description
  type                                 = "SECURE_WEB_GATEWAY"
  routing_mode                         = var.routing_mode
  ports                                = var.ports
  addresses                            = var.addresses
  allow_global_access                  = var.allow_global_access
  scope                                = var.scope
  network                              = var.network
  subnetwork                           = var.subnetwork
  gateway_security_policy              = google_network_security_gateway_security_policy.this.id
  certificate_urls                     = var.certificate_urls
  labels                               = var.labels
  delete_swg_autogen_router_on_destroy = var.delete_swg_autogen_router_on_destroy

  depends_on = [google_network_security_gateway_security_policy_rule.rules]
}
