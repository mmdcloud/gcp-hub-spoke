data "google_project" "project" {}

data "google_compute_image" "ubuntu_2404" {
  family  = "ubuntu-2404-lts-amd64"
  project = "ubuntu-os-cloud"
}

#---------------------------------------------------------------
# Hub-Spoke: all four VPCs attached as spokes to the same hub
#---------------------------------------------------------------
module "hub_spoke" {
  source                        = "./modules/hub-spoke"
  hub_name                      = var.hub_name
  hub_description               = var.hub_description
  export_psc                    = true
  export_psc_global_google_apis = true
  export_psc_published_services = true
  spokes = [
    # {
    #   spoke_name = "shared-services-spoke"
    #   location   = "global"
    #   linked_vpc_network = {
    #     uri = module.shared_services_vpc.self_link
    #   }
    # },
    {
      spoke_name = "vpc1-spoke"
      location   = "global"
      linked_vpc_network = {
        uri = module.vpc1.self_link
      }
    },
    {
      spoke_name = "vpc2-spoke"
      location   = "global"
      linked_vpc_network = {
        uri = module.vpc2.self_link
      }
    },
    # {
    #   spoke_name = "psc-spoke"
    #   location   = "global"
    #   linked_vpc_network = {
    #     uri = module.consumer_vpc.self_link
    #   }
    # },
    # {
    #   spoke_name = "spoke-vpn-consumer"
    #   location   = "global"
    #   linked_vpc_network = {
    #     uri = module.vpn_consumer_vpc.self_link
    #   }
    # },
    # {
    #   spoke_name = "cloudsql-spoke"
    #   location   = "global"
    #   linked_vpc_network = {
    #     uri = module.cloudsql_vpc.self_link
    #   }
    # },
    # {
    #   spoke_name = "spoke-vpn-consumer-hybrid"
    #   location   = var.vpn_region
    #   linked_vpn_tunnels = {
    #     uris = [
    #       module.consumer_vpn.tunnel_ids["tunnel-0"],
    #       module.consumer_vpn.tunnel_ids["tunnel-1"]
    #     ]
    #     site_to_site_data_transfer = true
    #     include_import_ranges      = ["ALL_IPV4_RANGES"]
    #   }
    # }
  ]
}

# resource "google_network_connectivity_spoke" "cloudsql_producer" {
#   name     = "cloudsql-producer-spoke"
#   location = "global"
#   hub      = module.hub_spoke.hub_id

#   linked_producer_vpc_network {
#     network = module.cloudsql_vpc.self_link
#     peering = module.db.service_peering
#   }

#   depends_on = [module.hub_spoke, module.db]
# }