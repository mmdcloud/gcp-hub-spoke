# ---------------------------------------------------------------
# Core
# ---------------------------------------------------------------
project_id = "encoded-alpha-457108-e8"

# ---------------------------------------------------------------
# Compute instances
# ---------------------------------------------------------------
machine_type            = "e2-micro"
instance_startup_script = "sudo apt-get update; sudo apt-get install nginx -y"

# ---------------------------------------------------------------
# VPC1 / VPC2
# ---------------------------------------------------------------
vpc1_subnet_cidr = "10.1.0.0/24"
vpc2_subnet_cidr = "10.2.0.0/24"

# ---------------------------------------------------------------
# Private Service Connect
# ---------------------------------------------------------------
consumer_subnet_cidr       = "10.3.0.0/24"
producer_subnet_cidr       = "10.4.0.0/24"
producer_psc_subnet_cidr   = "10.20.0.0/24"
producer_proxy_subnet_cidr = "10.129.0.0/23"

artifact_repository_id   = "nodeapp"
cloud_run_service_name   = "nodeapp"
cloud_run_min_instances  = 2
cloud_run_max_instances  = 5
cloud_run_concurrency    = 80
cloud_run_container_port = 8080

# ---------------------------------------------------------------
# VPN
# ---------------------------------------------------------------
vpn_producer_subnet_cidr = "10.5.0.0/24"
vpn_consumer_subnet_cidr = "10.6.0.0/24"

producer_bgp_asn = 65001
consumer_bgp_asn = 65002

producer_router_interface_ip_range   = "169.254.0.1/30"
consumer_router_interface_ip_range   = "169.254.0.2/30"
producer_peer_ip_address             = "169.254.0.2"
consumer_peer_ip_address             = "169.254.0.1"
producer_router_interface_ip_range_2 = "169.254.1.1/30"
consumer_router_interface_ip_range_2 = "169.254.1.2/30"
producer_peer_ip_address_2           = "169.254.1.2"
consumer_peer_ip_address_2           = "169.254.1.1"

# ---------------------------------------------------------------
# Cloud SQL
# ---------------------------------------------------------------
cloudsql_vpc_region      = "us-central1"
cloudsql_vpc_subnet_cidr = "10.7.0.0/24"

# ---------------------------------------------------------------
# Hub-Spoke
# ---------------------------------------------------------------
hub_name                        = "hub"
hub_description                 = "NCC hub"
vpc1_region                     = "us-central1"
vpc2_region                     = "asia-south1"
psc_region                      = "us-central1"
vpn_region                      = "us-west1"
cloud_run_allow_unauthenticated = true

# ---------------------------------------------------------------
# Centralized Shared Services (DNS, SWP Egress, Google APIs PSC)
# ---------------------------------------------------------------
shared_services_region            = "us-central1"
shared_services_subnet_cidr       = "10.10.0.0/24"
shared_services_proxy_subnet_cidr = "10.129.2.0/23"
swp_gateway_ip                    = "10.10.0.100"
psc_google_apis_ip                = "10.250.0.10"
central_dns_domain                = "gcp.internal."
onprem_dns_domain                 = "onprem.internal."
onprem_dns_server_ips             = []