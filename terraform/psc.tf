
# #---------------------------------------------------------------
# # Private Service Connect Configuration
# #---------------------------------------------------------------
# module "consumer_vpc" {
#   source                          = "./modules/vpc"
#   vpc_name                        = "consumer-vpc"
#   delete_default_routes_on_create = false
#   auto_create_subnetworks         = false
#   routing_mode                    = "REGIONAL"
#   subnets = [
#     {
#       name                     = "consumer-subnet"
#       region                   = var.psc_region
#       purpose                  = "PRIVATE"
#       role                     = "ACTIVE"
#       private_ip_google_access = true
#       ip_cidr_range            = var.consumer_subnet_cidr
#     }
#   ]
#   firewall_data = [
#     {
#       name          = "psc-consumer-ssh"
#       source_ranges = ["35.235.240.0/20"]
#       target_tags   = ["psc-instance"]
#       allow_list = [
#         {
#           protocol = "tcp"
#           ports    = ["22"]
#         }
#       ]
#     },
#     {
#       name          = "psc-instance1-firewall"
#       source_ranges = [var.vpc1_subnet_cidr]
#       target_tags   = ["psc-instance"]
#       allow_list = [
#         {
#           protocol = "icmp"
#           ports    = []
#         }
#       ]
#     },
#     {
#       name          = "psc-instance2-firewall"
#       source_ranges = [var.vpc2_subnet_cidr]
#       target_tags   = ["psc-instance"]
#       allow_list = [
#         {
#           protocol = "icmp"
#           ports    = []
#         }
#       ]
#     },
#     {
#       name               = "psc-consumer-instance-firewall"
#       direction          = "INGRESS"
#       source_ranges      = [var.vpc1_subnet_cidr]
#       destination_ranges = [google_compute_address.psc_consumer_ip.address]
#       allow_list = [
#         {
#           protocol = "tcp"
#           ports    = ["80"]
#         }
#       ]
#     },
#     {
#       name          = "psc-vpn-allow"
#       target_tags   = ["psc-instance"]
#       source_ranges = [var.vpn_consumer_subnet_cidr]
#       allow_list = [
#         {
#           protocol = "icmp"
#           ports    = []
#         }
#       ]
#     }
#   ]
# }

# module "producer_vpc" {
#   source                          = "./modules/vpc"
#   vpc_name                        = "producer-vpc"
#   delete_default_routes_on_create = false
#   auto_create_subnetworks         = false
#   routing_mode                    = "REGIONAL"
#   subnets = [
#     {
#       name                     = "producer-subnet"
#       region                   = var.psc_region
#       purpose                  = "PRIVATE"
#       private_ip_google_access = true
#       role                     = "ACTIVE"
#       ip_cidr_range            = var.producer_subnet_cidr
#     },
#     {
#       name                     = "psc-subnet"
#       region                   = var.psc_region
#       purpose                  = "PRIVATE_SERVICE_CONNECT"
#       private_ip_google_access = true
#       role                     = "ACTIVE"
#       ip_cidr_range            = var.producer_psc_subnet_cidr
#     },
#     {
#       name                     = "proxy-only-subnet"
#       region                   = var.psc_region
#       purpose                  = "REGIONAL_MANAGED_PROXY"
#       private_ip_google_access = false
#       role                     = "ACTIVE"
#       ip_cidr_range            = var.producer_proxy_subnet_cidr
#     }
#   ]
#   firewall_data = []
# }

# module "artifact_registry" {
#   source        = "./modules/artifact-registry"
#   project_id    = var.project_id
#   artifact_type = "DOCKER"
#   location      = var.psc_region
#   description   = "nodeapp code repository"
#   repository_id = var.artifact_repository_id
# }

# resource "null_resource" "build_and_push_image" {
#   triggers = {
#     always_run = timestamp()
#   }
#   provisioner "local-exec" {
#     command = "bash ${path.cwd}/../src/artifact_push.sh ${var.psc_region} ${data.google_project.project.project_id}"
#   }

#   depends_on = [
#     module.artifact_registry
#   ]
# }

# module "cloud_run_service_account" {
#   source        = "./modules/service-account"
#   account_id    = "cloud-run-sa"
#   display_name  = "Cloud Run Service Account"
#   project_id    = data.google_project.project.project_id
#   member_prefix = "serviceAccount"
#   permissions = [
#     "roles/artifactregistry.reader"
#   ]
# }

# module "cloud_run_service" {
#   source                           = "./modules/cloud-run"
#   project_id                       = var.project_id
#   type                             = "SERVICE"
#   deletion_protection              = false # should be true for production
#   ingress                          = "INGRESS_TRAFFIC_INTERNAL_ONLY"
#   service_account                  = module.cloud_run_service_account.sa_email
#   location                         = var.psc_region
#   min_instance_count               = var.cloud_run_min_instances
#   max_instance_count               = var.cloud_run_max_instances
#   max_instance_request_concurrency = var.cloud_run_concurrency
#   name                             = var.cloud_run_service_name
#   volumes                          = []
#   traffic = [
#     {
#       traffic_type         = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
#       traffic_type_percent = 100
#     }
#   ]
#   containers = [
#     {
#       port              = var.cloud_run_container_port
#       env               = []
#       volume_mounts     = []
#       cpu_idle          = true
#       startup_cpu_boost = true
#       image             = "${var.psc_region}-docker.pkg.dev/${data.google_project.project.project_id}/${var.artifact_repository_id}/${var.cloud_run_service_name}:latest"
#     }
#   ]
#   depends_on = [null_resource.build_and_push_image]
# }

# resource "google_cloud_run_service_iam_member" "cloud_run_access" {
#   count    = var.cloud_run_allow_unauthenticated ? 1 : 0
#   location = var.psc_region
#   project  = var.project_id
#   service  = module.cloud_run_service.service_name
#   role     = "roles/run.invoker"
#   member   = "allUsers"
# }

# module "service_neg" {
#   source   = "./modules/network_endpoint_groups"
#   type     = "REGIONAL"
#   neg_name = "service-neg"
#   neg_type = "SERVERLESS"
#   location = var.psc_region
#   cloud_run = {
#     service = module.cloud_run_service.service_name
#   }
# }

# module "lb" {
#   source             = "./modules/load-balancer"
#   project_id         = var.project_id
#   name               = "internal-lb"
#   load_balancer_type = "INTERNAL"
#   region             = var.psc_region
#   network            = module.producer_vpc.self_link
#   subnetwork         = module.producer_vpc.subnets["producer-subnet"].name

#   backends = {
#     lb = {
#       is_default          = true
#       protocol            = "HTTP"
#       port_name           = "http"
#       is_serverless_neg   = true
#       manage_health_check = false
#       groups = [
#         { group = module.service_neg.regional_endpoint_id }
#       ]
#     }
#   }

#   enable_ssl              = false
#   enable_http             = true
#   managed_ssl_certificate = false
#   enable_cloud_armor      = false
#   depends_on              = [module.cloud_run_service]
# }

# resource "google_compute_service_attachment" "psc_attachment" {
#   name                  = "psc-attachment"
#   region                = var.psc_region
#   description           = "Private Service Connect attachment for Cloud Run"
#   project               = var.project_id
#   enable_proxy_protocol = false
#   connection_preference = "ACCEPT_AUTOMATIC"
#   nat_subnets           = [module.producer_vpc.subnets["psc-subnet"].name]
#   target_service        = module.lb.http_forwarding_rule_id
# }

# resource "google_compute_address" "psc_consumer_ip" {
#   project      = var.project_id
#   name         = "psc-consumer-ip"
#   address_type = "INTERNAL"
#   purpose      = "GCE_ENDPOINT"
#   region       = var.psc_region
#   subnetwork   = module.consumer_vpc.subnets["consumer-subnet"].name
# }

# resource "google_compute_forwarding_rule" "psc_consumer_forwarding_rule" {
#   name                  = "psc-consumer-forwarding-rule"
#   project               = var.project_id
#   region                = var.psc_region
#   load_balancing_scheme = ""
#   target                = "projects/${var.project_id}/regions/${var.psc_region}/serviceAttachments/${google_compute_service_attachment.psc_attachment.name}"
#   ip_address            = google_compute_address.psc_consumer_ip.self_link
#   network               = module.consumer_vpc.vpc_id
# }

# module "consumer_instance" {
#   source                    = "./modules/compute"
#   name                      = "psc-instance"
#   machine_type              = var.machine_type
#   zone                      = "${var.psc_region}-a"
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
#       network        = module.consumer_vpc.vpc_id
#       subnetwork     = module.consumer_vpc.subnets["consumer-subnet"].name
#       access_configs = []
#     }
#   ]
#   tags = ["psc-instance"]
# }