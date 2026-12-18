# # ------------------------------------------------------------------------------
# # Shared Services VPC (Centralized Egress Proxy, Global Google APIs PSC, Cloud DNS)
# # ------------------------------------------------------------------------------
# module "shared_services_vpc" {
#   source                          = "./modules/vpc"
#   vpc_name                        = "shared-services-vpc"
#   delete_default_routes_on_create = false
#   auto_create_subnetworks         = false
#   routing_mode                    = "GLOBAL"
#   subnets = [
#     {
#       name                     = "shared-services-subnet"
#       region                   = var.shared_services_region
#       purpose                  = "PRIVATE"
#       role                     = "ACTIVE"
#       private_ip_google_access = true
#       ip_cidr_range            = var.shared_services_subnet_cidr
#     },
#     {
#       name                     = "swp-proxy-only-subnet"
#       region                   = var.shared_services_region
#       purpose                  = "REGIONAL_MANAGED_PROXY"
#       role                     = "ACTIVE"
#       private_ip_google_access = false
#       ip_cidr_range            = var.shared_services_proxy_subnet_cidr
#     }
#   ]
#   firewall_data = [
#     {
#       name = "shared-services-allow-swp-egress"
#       source_ranges = [
#         var.vpc1_subnet_cidr,
#         var.vpc2_subnet_cidr,
#         var.consumer_subnet_cidr,
#         var.vpn_consumer_subnet_cidr,
#         var.vpn_producer_subnet_cidr
#       ]
#       allow_list = [
#         {
#           protocol = "tcp"
#           ports    = ["8080"]
#         }
#       ]
#     },
#     {
#       name = "shared-services-allow-inbound-dns"
#       source_ranges = [
#         var.vpn_producer_subnet_cidr,
#         var.vpc1_subnet_cidr,
#         var.vpc2_subnet_cidr,
#         var.consumer_subnet_cidr,
#         var.vpn_consumer_subnet_cidr
#       ]
#       allow_list = [
#         {
#           protocol = "tcp"
#           ports    = ["53"]
#         },
#         {
#           protocol = "udp"
#           ports    = ["53"]
#         }
#       ]
#     }
#   ]
# }

# # ------------------------------------------------------------------------------
# # Centralized PSC Endpoint for Global Google APIs (target = "all-apis")
# # Propagated across all NCC spokes via export_psc_config.global_google_apis = true
# # ------------------------------------------------------------------------------
# resource "google_compute_global_address" "psc_google_apis_ip" {
#   project      = var.project_id
#   name         = "psc-google-apis-ip"
#   address_type = "INTERNAL"
#   purpose      = "PRIVATE_SERVICE_CONNECT"
#   network      = module.shared_services_vpc.vpc_id
#   address      = var.psc_google_apis_ip
# }

# resource "google_compute_global_forwarding_rule" "psc_google_apis" {
#   project               = var.project_id
#   name                  = "pscapis" # GCP requires <=20 lowercase alphanumeric chars for Google APIs PSC
#   target                = "all-apis"
#   network               = module.shared_services_vpc.vpc_id
#   ip_address            = google_compute_global_address.psc_google_apis_ip.id
#   load_balancing_scheme = ""
#   no_automate_dns_zone  = true
# }

# # ------------------------------------------------------------------------------
# # Centralized Internet Egress Proxy (GCP Secure Web Proxy in Explicit Mode)
# # Reachable across all NCC spokes (allow_global_access = true) via proxy.egress.gcp.internal:8080
# # ------------------------------------------------------------------------------
# module "central_swp" {
#   source              = "./modules/secure-web-proxy"
#   project_id          = var.project_id
#   name                = "central-egress-swp"
#   region              = var.shared_services_region
#   network             = module.shared_services_vpc.vpc_id
#   subnetwork          = module.shared_services_vpc.subnets["shared-services-subnet"].id
#   ports               = [8080]
#   addresses           = [var.swp_gateway_ip]
#   allow_global_access = true
#   routing_mode        = "EXPLICIT_ROUTING_MODE"
#   scope               = "central-egress-swp"

#   rules = {
#     allow-ubuntu-apt = {
#       priority        = 100
#       basic_profile   = "ALLOW"
#       description     = "Allow Ubuntu/Canonical apt package repositories"
#       session_matcher = "host() == 'ubuntu.com' || host().endsWith('.ubuntu.com') || host().endsWith('.canonical.com')"
#     }
#     allow-debian-apt = {
#       priority        = 110
#       basic_profile   = "ALLOW"
#       description     = "Allow Debian apt package repositories"
#       session_matcher = "host() == 'debian.org' || host().endsWith('.debian.org')"
#     }
#     allow-pypi = {
#       priority        = 120
#       basic_profile   = "ALLOW"
#       description     = "Allow PyPI package downloads for Python workloads"
#       session_matcher = "host() == 'pypi.org' || host().endsWith('.pypi.org') || host() == 'files.pythonhosted.org'"
#     }
#     allow-github = {
#       priority        = 130
#       basic_profile   = "ALLOW"
#       description     = "Allow GitHub access"
#       session_matcher = "host() == 'github.com' || host().endsWith('.githubusercontent.com')"
#     }
#     allow-google-apis = {
#       priority        = 140
#       basic_profile   = "ALLOW"
#       description     = "Allow Google APIs and Artifact Registry domains"
#       session_matcher = "host().endsWith('.googleapis.com') || host().endsWith('.pkg.dev') || host().endsWith('.gcr.io')"
#     }
#     deny-all-other = {
#       priority        = 65534
#       basic_profile   = "DENY"
#       description     = "Default-deny all unapproved outbound web traffic"
#       session_matcher = "true"
#     }
#   }

#   depends_on = [module.shared_services_vpc]
# }
