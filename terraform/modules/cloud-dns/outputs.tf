output "private_zone_names" {
  description = "Names of created authoritative private DNS zones."
  value       = { for k, v in google_dns_managed_zone.private : k => v.name }
}

output "peering_zone_names" {
  description = "Names of created Cloud DNS peering zones."
  value       = { for k, v in google_dns_managed_zone.peering : k => v.name }
}

output "forwarding_zone_names" {
  description = "Names of created outbound forwarding DNS zones."
  value       = { for k, v in google_dns_managed_zone.forwarding : k => v.name }
}

output "inbound_policy_names" {
  description = "Names of created Cloud DNS inbound policies."
  value       = { for k, v in google_dns_policy.inbound : k => v.name }
}
