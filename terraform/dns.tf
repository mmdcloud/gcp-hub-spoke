# locals {
#   spoke_dns_networks = [
#     module.vpc1.self_link,
#     module.vpc2.self_link,
#     module.consumer_vpc.self_link,
#     module.vpn_consumer_vpc.self_link,
#     module.cloudsql_vpc.self_link,
#   ]
# }

# # ------------------------------------------------------------------------------
# # Centralized Hub-and-Spoke Cloud DNS
# # - Authoritative private zones live on shared-services-vpc
# # - All spoke VPCs resolve via Cloud DNS Peering (no raw IPs across spokes)
# # - Inbound forwarding exposes *.gcp.internal to hybrid/on-prem VPN peers
# # ------------------------------------------------------------------------------
# module "central_dns" {
#   source     = "./modules/cloud-dns"
#   project_id = var.project_id

#   private_zones = {
#     "gcp-internal-zone" = {
#       dns_name         = var.central_dns_domain
#       description      = "Centralized private DNS zone for all NCC spoke services"
#       visible_networks = [module.shared_services_vpc.self_link]
#       enable_logging   = true
#       records = [
#         {
#           name    = "app.vpc1.${var.central_dns_domain}"
#           type    = "A"
#           ttl     = 300
#           rrdatas = [module.instance1.network_ip]
#         },
#         {
#           name    = "vm.vpc2.${var.central_dns_domain}"
#           type    = "A"
#           ttl     = 300
#           rrdatas = [module.instance2.network_ip]
#         },
#         {
#           name    = "psc-vm.consumer.${var.central_dns_domain}"
#           type    = "A"
#           ttl     = 300
#           rrdatas = [module.consumer_instance.network_ip]
#         },
#         {
#           name    = "psc-api.consumer.${var.central_dns_domain}"
#           type    = "A"
#           ttl     = 300
#           rrdatas = [google_compute_address.psc_consumer_ip.address]
#         },
#         {
#           name    = "db.sql.${var.central_dns_domain}"
#           type    = "A"
#           ttl     = 300
#           rrdatas = [module.db.db_ip_address]
#         },
#         {
#           name    = "vpn-consumer.vpn.${var.central_dns_domain}"
#           type    = "A"
#           ttl     = 300
#           rrdatas = [module.vpn_consumer_instance.network_ip]
#         },
#         {
#           name    = "vpn-producer.vpn.${var.central_dns_domain}"
#           type    = "A"
#           ttl     = 300
#           rrdatas = [module.vpn_producer_instance.network_ip]
#         },
#         {
#           name    = "proxy.egress.${var.central_dns_domain}"
#           type    = "A"
#           ttl     = 300
#           rrdatas = [var.swp_gateway_ip]
#         }
#       ]
#     }

#     "googleapis-psc-zone" = {
#       dns_name         = "googleapis.com."
#       description      = "Routes *.googleapis.com to the centralized all-apis PSC endpoint"
#       visible_networks = [module.shared_services_vpc.self_link]
#       enable_logging   = true
#       records = [
#         {
#           name    = "*.googleapis.com."
#           type    = "A"
#           ttl     = 300
#           rrdatas = [google_compute_global_address.psc_google_apis_ip.address]
#         },
#         {
#           name    = "googleapis.com."
#           type    = "A"
#           ttl     = 300
#           rrdatas = [google_compute_global_address.psc_google_apis_ip.address]
#         }
#       ]
#     }

#     "pkg-dev-psc-zone" = {
#       dns_name         = "pkg.dev."
#       description      = "Routes *.pkg.dev (Artifact Registry) to the centralized all-apis PSC endpoint"
#       visible_networks = [module.shared_services_vpc.self_link]
#       enable_logging   = true
#       records = [
#         {
#           name    = "*.pkg.dev."
#           type    = "A"
#           ttl     = 300
#           rrdatas = [google_compute_global_address.psc_google_apis_ip.address]
#         }
#       ]
#     }
#   }

#   # Spoke VPCs peer to shared-services-vpc for central internal & Google API DNS
#   peering_zones = {
#     "spoke-peer-gcp-internal" = {
#       dns_name         = var.central_dns_domain
#       description      = "Spoke peering to central gcp.internal private zone"
#       visible_networks = local.spoke_dns_networks
#       target_network   = module.shared_services_vpc.self_link
#     }
#     "spoke-peer-googleapis" = {
#       dns_name         = "googleapis.com."
#       description      = "Spoke peering to central googleapis.com PSC zone"
#       visible_networks = local.spoke_dns_networks
#       target_network   = module.shared_services_vpc.self_link
#     }
#     "spoke-peer-pkg-dev" = {
#       dns_name         = "pkg.dev."
#       description      = "Spoke peering to central pkg.dev PSC zone"
#       visible_networks = local.spoke_dns_networks
#       target_network   = module.shared_services_vpc.self_link
#     }
#   }

#   # Inbound forwarding policy on shared-services-vpc for hybrid/on-prem DNS queries
#   inbound_policies = {
#     "central-inbound-dns-policy" = {
#       description               = "Enables Cloud DNS inbound forwarder IPs in shared-services-vpc for VPN/on-prem resolution"
#       enable_inbound_forwarding = true
#       enable_logging            = true
#       networks                  = [module.shared_services_vpc.self_link]
#     }
#   }

#   # Optional outbound forwarding zone when on-premises DNS server IPs are supplied
#   forwarding_zones = length(var.onprem_dns_server_ips) > 0 ? {
#     "onprem-outbound-forwarding" = {
#       dns_name         = var.onprem_dns_domain
#       description      = "Forwards on-premises DNS queries across HA VPN"
#       visible_networks = concat([module.shared_services_vpc.self_link], local.spoke_dns_networks)
#       target_name_servers = [
#         for ip in var.onprem_dns_server_ips : {
#           ipv4_address    = ip
#           forwarding_path = "private"
#         }
#       ]
#     }
#   } : {}
# }
