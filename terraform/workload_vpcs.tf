# ---------------------------------------------------------------
# VPC1
# ---------------------------------------------------------------
module "vpc1" {
  source                          = "./modules/vpc"
  vpc_name                        = "vpc1"
  delete_default_routes_on_create = false
  auto_create_subnetworks         = false
  routing_mode                    = "REGIONAL"
  subnets = [
    {
      name                     = "vpc1-subnet"
      region                   = var.vpc1_region
      purpose                  = "PRIVATE"
      role                     = "ACTIVE"
      private_ip_google_access = true
      ip_cidr_range            = var.vpc1_subnet_cidr
    }
  ]
  firewall_data = [
    {
      name          = "vpc1-instance1-ssh"
      source_ranges = ["35.235.240.0/20"]
      target_tags   = ["vpc1-instance"]
      allow_list = [
        {
          protocol = "tcp"
          ports    = ["22"]
        }
      ]
    },
    {
      name          = "vpc1-instance2-firewall"
      source_ranges = [var.vpc2_subnet_cidr]
      target_tags   = ["vpc1-instance"]
      allow_list = [
        {
          protocol = "icmp"
          ports    = []
        }
      ]
    },
    {
      name          = "vpc1-psc-instance-ping"
      source_ranges = [var.consumer_subnet_cidr]
      target_tags   = ["vpc1-instance"]
      allow_list = [
        {
          protocol = "icmp"
          ports    = []
        }
      ]
    },
    # {
    #   name          = "psc-vpc1-firewall"
    #   source_ranges = [google_compute_address.psc_consumer_ip.address]
    #   target_tags   = ["vpc1-instance"]
    #   allow_list = [
    #     {
    #       protocol = "tcp"
    #       ports    = ["80"]
    #     }
    #   ]
    # },
    # {
    #   name          = "vpc1-vpn-allow"
    #   target_tags   = ["vpc1-instance"]
    #   source_ranges = [var.vpn_consumer_subnet_cidr]
    #   allow_list = [
    #     {
    #       protocol = "icmp"
    #       ports    = []
    #     }
    #   ]
    # }
  ]
}

module "instance1" {
  source                    = "./modules/compute"
  name                      = "connectivity-instance1"
  machine_type              = var.machine_type
  zone                      = "${var.vpc1_region}-a"
  metadata_startup_script   = var.instance_startup_script
  deletion_protection       = false # should be true for production
  allow_stopping_for_update = true

  boot_disk = {
    auto_delete = true
    device_name = "boot-disk"
    mode        = "READ_WRITE"
    image       = data.google_compute_image.ubuntu_2404.self_link
    size        = 10
    type        = "pd-ssd"
    labels = {
      environment = "production"
      team        = "platform-eng"
      cost_center = "cc-1042"
    }
  }

  network_interfaces = [
    {
      network        = module.vpc1.vpc_id
      subnetwork     = module.vpc1.subnets["vpc1-subnet"].name
      access_configs = []
    }
  ]
  tags = ["vpc1-instance"]
}

#---------------------------------------------------------------
# VPC2
#---------------------------------------------------------------
module "vpc2" {
  source                          = "./modules/vpc"
  vpc_name                        = "vpc2"
  delete_default_routes_on_create = false
  auto_create_subnetworks         = false
  routing_mode                    = "REGIONAL"
  subnets = [
    {
      name                     = "vpc2-subnet"
      region                   = var.vpc2_region
      purpose                  = "PRIVATE"
      role                     = "ACTIVE"
      private_ip_google_access = true
      ip_cidr_range            = var.vpc2_subnet_cidr
    }
  ]
  firewall_data = [
    {
      name          = "vpc2-instance2-ssh"
      source_ranges = ["35.235.240.0/20"]
      target_tags   = ["vpc2-instance"]
      allow_list = [
        {
          protocol = "tcp"
          ports    = ["22"]
        }
      ]
    },
    {
      name          = "vpc2-instance1-firewall"
      source_ranges = [var.vpc1_subnet_cidr]
      target_tags   = ["vpc2-instance"]
      allow_list = [
        {
          protocol = "icmp"
          ports    = []
        }
      ]
    },
    # {
    #   name          = "vpc2-psc-instance-ping"
    #   source_ranges = [var.consumer_subnet_cidr]
    #   target_tags   = ["vpc2-instance"]
    #   allow_list = [
    #     {
    #       protocol = "icmp"
    #       ports    = []
    #     }
    #   ]
    # },
    # {
    #   name          = "psc-vpc2-firewall"
    #   source_ranges = [google_compute_address.psc_consumer_ip.address]
    #   target_tags   = ["vpc2-instance"]
    #   allow_list = [
    #     {
    #       protocol = "tcp"
    #       ports    = ["80"]
    #     }
    #   ]
    # },
    # {
    #   name          = "vpc2-vpn-consumer-allow"
    #   target_tags   = ["vpc2-instance"]
    #   source_ranges = [var.vpn_consumer_subnet_cidr]
    #   allow_list = [
    #     {
    #       protocol = "icmp"
    #       ports    = []
    #     }
    #   ]
    # },
    # {
    #   name          = "vpc2-vpn-producer-allow"
    #   target_tags   = ["vpc2-instance"]
    #   source_ranges = [var.vpn_producer_subnet_cidr]
    #   allow_list = [
    #     {
    #       protocol = "icmp"
    #       ports    = []
    #     }
    #   ]
    # }
  ]
}

module "instance2" {
  source                    = "./modules/compute"
  name                      = "connectivity-instance2"
  machine_type              = var.machine_type
  zone                      = "${var.vpc2_region}-a"
  metadata_startup_script   = var.instance_startup_script
  deletion_protection       = false # should be true for production
  allow_stopping_for_update = true

  boot_disk = {
    auto_delete = true
    device_name = "boot-disk"
    mode        = "READ_WRITE"
    image       = data.google_compute_image.ubuntu_2404.self_link
    size        = 10
    type        = "pd-ssd"
    labels = {
      environment = "production"
      team        = "platform-eng"
      cost_center = "cc-1042"
    }
  }

  network_interfaces = [
    {
      network        = module.vpc2.vpc_id
      subnetwork     = module.vpc2.subnets["vpc2-subnet"].name
      access_configs = []
    }
  ]
  tags = ["vpc2-instance"]
}