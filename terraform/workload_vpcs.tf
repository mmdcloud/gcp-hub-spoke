# ---------------------------------------------------------------
# VPC1 (hosts Flask CRUD app connecting to Cloud SQL via NCC)
# ---------------------------------------------------------------
module "vpc1" {
  source                          = "./modules/vpc"
  vpc_name                        = "vpc1"
  delete_default_routes_on_create = false
  auto_create_subnetworks         = false
  routing_mode                    = "GLOBAL"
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
        },
        {
          protocol = "tcp"
          ports    = ["80", "5000"]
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
    {
      name          = "psc-vpc1-firewall"
      source_ranges = [var.consumer_subnet_cidr]
      target_tags   = ["vpc1-instance"]
      allow_list = [
        {
          protocol = "tcp"
          ports    = ["80", "5000"]
        }
      ]
    },
    {
      name          = "vpc1-vpn-allow"
      target_tags   = ["vpc1-instance"]
      source_ranges = [var.vpn_consumer_subnet_cidr, var.vpn_producer_subnet_cidr]
      allow_list = [
        {
          protocol = "icmp"
          ports    = []
        },
        {
          protocol = "tcp"
          ports    = ["80", "5000"]
        }
      ]
    }
  ]
}

# Cloud NAT for private instance1 to install Python/Flask packages on boot
resource "google_compute_router" "vpc1_router" {
  name    = "vpc1-nat-router"
  region  = var.vpc1_region
  network = module.vpc1.vpc_id
}

resource "google_compute_router_nat" "vpc1_nat" {
  name                               = "vpc1-nat"
  router                             = google_compute_router.vpc1_router.name
  region                             = var.vpc1_region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}

module "instance1" {
  source                    = "./modules/compute"
  name                      = "connectivity-instance1"
  machine_type              = var.machine_type
  zone                      = "${var.vpc1_region}-a"
  deletion_protection       = false # should be true for production
  allow_stopping_for_update = true

  metadata_startup_script = <<-EOF
    #!/bin/bash
    set -euo pipefail

    apt-get update -y
    apt-get install -y python3-venv python3-pip

    mkdir -p /opt/cloudsql-app
    echo "${base64encode(file("${path.module}/../src/cloudsql-app/app.py"))}" | base64 -d > /opt/cloudsql-app/app.py
    echo "${base64encode(file("${path.module}/../src/cloudsql-app/requirements.txt"))}" | base64 -d > /opt/cloudsql-app/requirements.txt

    cat <<'ENVEOF' > /opt/cloudsql-app/.env
    DB_HOST=${module.db.db_ip_address}
    DB_PORT=3306
    DB_NAME=${module.db.db_name}
    DB_USER=${module.db.db_user}
    DB_PASSWORD=${module.db.db_password}
    PORT=80
    ENVEOF
    chmod 600 /opt/cloudsql-app/.env

    python3 -m venv /opt/cloudsql-app/venv
    /opt/cloudsql-app/venv/bin/pip install --no-cache-dir -r /opt/cloudsql-app/requirements.txt

    cat <<'SVCEOF' > /etc/systemd/system/cloudsql-app.service
    [Unit]
    Description=Cloud SQL Flask CRUD App
    After=network-online.target
    Wants=network-online.target

    [Service]
    Type=simple
    WorkingDirectory=/opt/cloudsql-app
    EnvironmentFile=/opt/cloudsql-app/.env
    ExecStart=/opt/cloudsql-app/venv/bin/gunicorn --bind 0.0.0.0:80 --workers 2 app:app
    Restart=always
    RestartSec=5

    [Install]
    WantedBy=multi-user.target
    SVCEOF

    systemctl daemon-reload
    systemctl enable --now cloudsql-app.service
  EOF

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

  depends_on = [module.db, google_compute_router_nat.vpc1_nat]
}

#---------------------------------------------------------------
# VPC2
#---------------------------------------------------------------
module "vpc2" {
  source                          = "./modules/vpc"
  vpc_name                        = "vpc2"
  delete_default_routes_on_create = false
  auto_create_subnetworks         = false
  routing_mode                    = "GLOBAL"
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
    {
      name          = "vpc2-vpn-consumer-allow"
      target_tags   = ["vpc2-instance"]
      source_ranges = [var.vpn_consumer_subnet_cidr]
      allow_list = [
        {
          protocol = "icmp"
          ports    = []
        },
        {
          protocol = "tcp"
          ports    = ["80"]
        }
      ]
    },
    {
      name          = "vpc2-vpn-producer-allow"
      target_tags   = ["vpc2-instance"]
      source_ranges = [var.vpn_producer_subnet_cidr]
      allow_list = [
        {
          protocol = "icmp"
          ports    = []
        },
        {
          protocol = "tcp"
          ports    = ["80"]
        }
      ]
    }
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
