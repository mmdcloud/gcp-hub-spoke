output "instance1_ip" {
  value = module.instance1.network_ip
}

output "instance2_ip" {
  value = module.instance2.network_ip
}

# output "cloudsql_private_ip" {
#   value = module.db.db_ip_address
# }

# output "psc_consumer_ip" {
#   value = google_compute_address.psc_consumer_ip.address
# }

# output "vpn_consumer_ip" {
#   value = module.vpn_consumer_instance.network_ip
# }

# output "vpn_producer_ip" {
#   value = module.vpn_producer_instance.network_ip
# }

# output "swp_proxy_address" {
#   description = "Centralized Secure Web Proxy address (port 8080) reachable across all NCC spokes."
#   value       = "${var.swp_gateway_ip}:8080"
# }

# output "psc_google_apis_ip" {
#   description = "Centralized PSC endpoint IP for global Google APIs (all-apis) propagated via NCC."
#   value       = google_compute_global_address.psc_google_apis_ip.address
# }

# output "dns_records" {
#   description = "Centralized Cloud DNS hostnames available across all peered spoke VPCs."
#   value = {
#     flask_app    = "app.vpc1.${trimsuffix(var.central_dns_domain, ".")}"
#     vpc2_vm      = "vm.vpc2.${trimsuffix(var.central_dns_domain, ".")}"
#     psc_vm       = "psc-vm.consumer.${trimsuffix(var.central_dns_domain, ".")}"
#     psc_cloudrun = "psc-api.consumer.${trimsuffix(var.central_dns_domain, ".")}"
#     cloudsql     = "db.sql.${trimsuffix(var.central_dns_domain, ".")}"
#     vpn_consumer = "vpn-consumer.vpn.${trimsuffix(var.central_dns_domain, ".")}"
#     vpn_producer = "vpn-producer.vpn.${trimsuffix(var.central_dns_domain, ".")}"
#     egress_proxy = "proxy.egress.${trimsuffix(var.central_dns_domain, ".")}:8080"
#   }
# }
