output "gateway_id" {
  description = "Resource ID of the Secure Web Proxy gateway."
  value       = google_network_services_gateway.this.id
}

output "gateway_addresses" {
  description = "Internal IPv4 addresses allocated to the Secure Web Proxy gateway."
  value       = google_network_services_gateway.this.addresses
}

output "security_policy_id" {
  description = "Resource ID of the Gateway Security Policy."
  value       = google_network_security_gateway_security_policy.this.id
}

output "security_policy_name" {
  description = "Name of the Gateway Security Policy."
  value       = google_network_security_gateway_security_policy.this.name
}
