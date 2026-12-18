# # -----------------------------------------------------------------------------------------
# # Registering vault provider
# # -----------------------------------------------------------------------------------------
# data "vault_generic_secret" "vpn_shared_secret" {
#   path = "secret/vpn-shared-secret"
# }

# # --------------------------------------------------------------------------
# # VPN Configuration
# # --------------------------------------------------------------------------
# module "vpn_shared_secret" {
#   source              = "./modules/secret-manager"
#   deletion_protection = false
#   secret_data         = tostring(data.vault_generic_secret.vpn_shared_secret.data["secret"])
#   secret_id           = "vpn_shared_secret"
# }

# module "vpn_producer_vpc" {
#   source                          = "./modules/vpc"
#   vpc_name                        = "vpn-producer-vpc"
#   delete_default_routes_on_create = false
#   auto_create_subnetworks         = false
#   routing_mode                    = "GLOBAL"
#   subnets = [
#     {
#       name                     = "vpn-producer-subnet"
#       region                   = var.vpn_region
#       purpose                  = "PRIVATE"
#       role                     = "ACTIVE"
#       private_ip_google_access = true
#       ip_cidr_range            = var.vpn_producer_subnet_cidr
#     }
#   ]
#   firewall_data = [
#     {
#       name          = "vpn-producer-ssh"
#       source_ranges = ["35.235.240.0/20"]
#       target_tags   = ["vpn-producer-instance"]
#       allow_list = [
#         {
#           protocol = "tcp"
#           ports    = ["22"]
#         }
#       ]
#     },
#     {
#       name          = "vpn-producer-vpc-allow-from-consumer-vpn"
#       target_tags   = ["vpn-producer-instance"]
#       source_ranges = [var.vpn_consumer_subnet_cidr]
#       allow_list = [
#         {
#           protocol = "icmp"
#           ports    = []
#         }
#       ]
#     },
#     {
#       name          = "vpn-producer-instance2-firewall"
#       source_ranges = [var.vpc2_subnet_cidr]
#       target_tags   = ["vpn-producer-instance"]
#       allow_list = [
#         {
#           protocol = "icmp"
#           ports    = []
#         },
#         {
#           protocol = "tcp"
#           ports    = ["80"]
#         }
#       ]
#     },
#     {
#       name          = "vpn-producer-psc-firewall"
#       source_ranges = [var.consumer_subnet_cidr]
#       target_tags   = ["vpn-producer-instance"]
#       allow_list = [
#         {
#           protocol = "icmp"
#           ports    = []
#         },
#         {
#           protocol = "tcp"
#           ports    = ["80"]
#         }
#       ]
#     },
#     {
#       name          = "vpn-producer-allow-cloud-dns-forwarding"
#       source_ranges = ["35.199.192.0/19"]
#       target_tags   = ["vpn-producer-instance"]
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

# module "vpn_consumer_vpc" {
#   source                          = "./modules/vpc"
#   vpc_name                        = "vpn-consumer-vpc"
#   delete_default_routes_on_create = false
#   auto_create_subnetworks         = false
#   routing_mode                    = "GLOBAL"
#   subnets = [
#     {
#       name                     = "vpn-consumer-subnet"
#       region                   = var.vpn_region
#       purpose                  = "PRIVATE"
#       role                     = "ACTIVE"
#       private_ip_google_access = true
#       ip_cidr_range            = var.vpn_consumer_subnet_cidr
#     }
#   ]
#   firewall_data = [
#     {
#       name          = "vpn-consumer-ssh"
#       source_ranges = ["35.235.240.0/20"]
#       target_tags   = ["vpn-consumer-instance"]
#       allow_list = [
#         {
#           protocol = "tcp"
#           ports    = ["22"]
#         }
#       ]
#     },
#     {
#       name          = "vpn-instance1-firewall"
#       source_ranges = [var.vpc1_subnet_cidr]
#       target_tags   = ["vpn-consumer-instance"]
#       allow_list = [
#         {
#           protocol = "icmp"
#           ports    = []
#         }
#       ]
#     },
#     {
#       name          = "vpn-instance2-firewall"
#       source_ranges = [var.vpc2_subnet_cidr]
#       target_tags   = ["vpn-consumer-instance"]
#       allow_list = [
#         {
#           protocol = "icmp"
#           ports    = []
#         },
#         {
#           protocol = "tcp"
#           ports    = ["80"]
#         }
#       ]
#     },
#     {
#       name          = "consumer-instance-vpn-firewall"
#       source_ranges = [var.consumer_subnet_cidr]
#       target_tags   = ["vpn-consumer-instance"]
#       allow_list = [
#         {
#           protocol = "icmp"
#           ports    = []
#         },
#         {
#           protocol = "tcp"
#           ports    = ["80"]
#         }
#       ]
#     },
#     {
#       name          = "vpn-consumer-vpc-allow-from-producer-vpn"
#       target_tags   = ["vpn-consumer-instance"]
#       source_ranges = [var.vpn_producer_subnet_cidr]
#       allow_list = [
#         {
#           protocol = "icmp"
#           ports    = []
#         }
#       ]
#     }
#   ]
# }

# module "producer_vpn" {
#   source     = "./modules/vpn-ha"
#   name       = "producer-vpn-gw"
#   project_id = var.project_id
#   region     = var.vpn_region
#   network    = module.vpn_producer_vpc.vpc_id
#   stack_type = "IPV4_ONLY"

#   router_asn = var.producer_bgp_asn

#   # Peer gateway is the consumer side's HA VPN gateway created below.
#   peer_gcp_gateway = module.consumer_vpn.self_link

#   tunnels = {
#     tunnel-0 = {
#       bgp_peer = {
#         address = var.producer_peer_ip_address
#         asn     = var.consumer_bgp_asn
#       }
#       bgp_session_range     = var.producer_router_interface_ip_range
#       vpn_gateway_interface = 0
#       shared_secret         = module.vpn_shared_secret.secret_data
#     }
#     tunnel-1 = {
#       bgp_peer = {
#         address = var.producer_peer_ip_address_2
#         asn     = var.consumer_bgp_asn
#       }
#       bgp_session_range     = var.producer_router_interface_ip_range_2
#       vpn_gateway_interface = 1
#       shared_secret         = module.vpn_shared_secret.secret_data
#     }
#   }
# }

# module "consumer_vpn" {
#   source     = "./modules/vpn-ha"
#   name       = "consumer-vpn-gw"
#   project_id = var.project_id
#   region     = var.vpn_region
#   network    = module.vpn_consumer_vpc.vpc_id
#   stack_type = "IPV4_ONLY"

#   router_asn = var.consumer_bgp_asn

#   # Advertise consumer VPN's own subnets plus spoke VPC CIDRs reachable via NCC hub.
#   router_advertise_config = {
#     mode   = "CUSTOM"
#     groups = ["ALL_SUBNETS"]
#     ip_ranges = {
#       (var.vpc1_subnet_cidr)            = "vpc1 subnet via NCC hub"
#       (var.vpc2_subnet_cidr)            = "vpc2 subnet via NCC hub"
#       (var.consumer_subnet_cidr)        = "psc consumer subnet via NCC hub"
#       (var.shared_services_subnet_cidr) = "shared-services subnet (SWP and inbound Cloud DNS) via NCC hub"
#       "${var.psc_google_apis_ip}/32"    = "centralized Google APIs PSC endpoint via NCC hub"
#     }
#   }

#   # Peer gateway is the producer side's HA VPN gateway created above.
#   peer_gcp_gateway = module.producer_vpn.self_link

#   tunnels = {
#     tunnel-0 = {
#       bgp_peer = {
#         address = var.consumer_peer_ip_address
#         asn     = var.producer_bgp_asn
#       }
#       bgp_session_range     = var.consumer_router_interface_ip_range
#       vpn_gateway_interface = 0
#       shared_secret         = module.vpn_shared_secret.secret_data
#     }
#     tunnel-1 = {
#       bgp_peer = {
#         address = var.consumer_peer_ip_address_2
#         asn     = var.producer_bgp_asn
#       }
#       bgp_session_range     = var.consumer_router_interface_ip_range_2
#       vpn_gateway_interface = 1
#       shared_secret         = module.vpn_shared_secret.secret_data
#     }
#   }
# }

# module "vpn_consumer_instance" {
#   source                    = "./modules/compute"
#   name                      = "vpn-consumer-instance"
#   machine_type              = var.machine_type
#   zone                      = "${var.vpn_region}-a"
#   metadata_startup_script   = var.instance_startup_script
#   deletion_protection       = false # should be true for production
#   allow_stopping_for_update = true

#   boot_disk = {
#     auto_delete = true
#     device_name = "boot-disk"
#     mode        = "READ_WRITE"
#     image       = data.google_compute_image.ubuntu_2404.self_link
#     size        = 10
#     type        = "pd-ssd"
#     labels = {
#       environment = "production"
#       team        = "platform-eng"
#       cost_center = "cc-1042"
#     }
#   }

#   network_interfaces = [
#     {
#       network        = module.vpn_consumer_vpc.vpc_id
#       subnetwork     = module.vpn_consumer_vpc.subnets["vpn-consumer-subnet"].name
#       access_configs = []
#     }
#   ]
#   tags = ["vpn-consumer-instance"]
# }

# module "vpn_producer_instance" {
#   source                    = "./modules/compute"
#   name                      = "vpn-producer-instance"
#   machine_type              = var.machine_type
#   zone                      = "${var.vpn_region}-a"
#   metadata_startup_script   = var.instance_startup_script
#   deletion_protection       = false # should be true for production
#   allow_stopping_for_update = true

#   boot_disk = {
#     auto_delete = true
#     device_name = "boot-disk"
#     mode        = "READ_WRITE"
#     image       = data.google_compute_image.ubuntu_2404.self_link
#     size        = 10
#     type        = "pd-ssd"
#     labels = {
#       environment = "production"
#       team        = "platform-eng"
#       cost_center = "cc-1042"
#     }
#   }

#   network_interfaces = [
#     {
#       network        = module.vpn_producer_vpc.vpc_id
#       subnetwork     = module.vpn_producer_vpc.subnets["vpn-producer-subnet"].name
#       access_configs = []
#     }
#   ]
#   tags = ["vpn-producer-instance"]
# }
