#---------------------------------------------------------------
# Core
#---------------------------------------------------------------
variable "project_id" {
  description = "GCP project ID that all resources will be deployed into."
  type        = string
  default     = "encoded-alpha-457108-e8"
}

variable "vpc1_region" {
  description = "GCP region used for all regional resources (subnets, routers, VPN gateways, Cloud Run, LB, etc.)."
  type        = string
  default     = "us-central1"
}

variable "vpc2_region" {
  description = "GCP region used for all regional resources (subnets, routers, VPN gateways, Cloud Run, LB, etc.)."
  type        = string
  default     = "us-central1"
}

variable "psc_region" {
  description = "GCP region used for all regional resources (subnets, routers, VPN gateways, Cloud Run, LB, etc.)."
  type        = string
  default     = "us-central1"
}

variable "vpn_region" {
  description = "GCP region used for all regional resources (subnets, routers, VPN gateways, Cloud Run, LB, etc.)."
  type        = string
  default     = "us-central1"
}

#---------------------------------------------------------------
# Compute instances (shared across instance1 / instance2 / consumer / vpn-consumer)
#---------------------------------------------------------------
variable "machine_type" {
  description = "Machine type used for all demo compute instances."
  type        = string
  default     = "e2-micro"
}

variable "instance_startup_script" {
  description = "Startup script executed on all demo compute instances."
  type        = string
  default     = "sudo apt-get update; sudo apt-get install nginx -y"
}

#---------------------------------------------------------------
# VPC1 / VPC2 (hub-spoke)
#---------------------------------------------------------------
variable "vpc1_subnet_cidr" {
  description = "CIDR range for the vpc1 subnet."
  type        = string
  default     = "10.1.0.0/24"
}

variable "vpc2_subnet_cidr" {
  description = "CIDR range for the vpc2 subnet."
  type        = string
  default     = "10.2.0.0/24"
}

#---------------------------------------------------------------
# Private Service Connect (consumer / producer VPCs)
#---------------------------------------------------------------
variable "consumer_subnet_cidr" {
  description = "CIDR range for the PSC consumer subnet."
  type        = string
  default     = "10.3.0.0/24"
}

variable "producer_subnet_cidr" {
  description = "CIDR range for the PSC producer (PRIVATE) subnet."
  type        = string
  default     = "10.4.0.0/24"
}

variable "producer_psc_subnet_cidr" {
  description = "CIDR range for the PRIVATE_SERVICE_CONNECT (NAT) subnet in the producer VPC."
  type        = string
  default     = "10.20.0.0/24"
}

variable "producer_proxy_subnet_cidr" {
  description = "CIDR range for the REGIONAL_MANAGED_PROXY subnet in the producer VPC."
  type        = string
  default     = "10.129.0.0/23"
}

variable "artifact_repository_id" {
  description = "Artifact Registry repository ID for the nodeapp image."
  type        = string
  default     = "nodeapp"
}

variable "cloud_run_service_name" {
  description = "Name of the Cloud Run service."
  type        = string
  default     = "nodeapp"
}

variable "cloud_run_min_instances" {
  description = "Minimum instance count for the Cloud Run service."
  type        = number
  default     = 2
}

variable "cloud_run_max_instances" {
  description = "Maximum instance count for the Cloud Run service."
  type        = number
  default     = 5
}

variable "cloud_run_concurrency" {
  description = "Max concurrent requests per Cloud Run instance."
  type        = number
  default     = 80
}

variable "cloud_run_container_port" {
  description = "Container port exposed by the Cloud Run service."
  type        = number
  default     = 8080
}

variable "cloud_run_allow_unauthenticated" {
  description = "Whether to allow unauthenticated requests or not"
  type        = bool
  default     = false
}

#---------------------------------------------------------------
# VPN (producer / consumer VPCs, routers, tunnels)
#---------------------------------------------------------------
variable "vpn_producer_subnet_cidr" {
  description = "CIDR range for the VPN producer subnet."
  type        = string
  default     = "10.5.0.0/24"
}

variable "vpn_consumer_subnet_cidr" {
  description = "CIDR range for the VPN consumer subnet."
  type        = string
  default     = "10.6.0.0/24"
}

variable "producer_bgp_asn" {
  description = "BGP ASN for the producer-side Cloud Router."
  type        = number
  default     = 65001
}

variable "consumer_bgp_asn" {
  description = "BGP ASN for the consumer-side Cloud Router."
  type        = number
  default     = 65002
}

variable "producer_router_interface_ip_range" {
  description = "Link-local IP range for the producer router interface (BGP session)."
  type        = string
  default     = "169.254.0.1/30"
}

variable "consumer_router_interface_ip_range" {
  description = "Link-local IP range for the consumer router interface (BGP session)."
  type        = string
  default     = "169.254.0.2/30"
}

variable "producer_peer_ip_address" {
  description = "Peer IP address used by the producer router's BGP peer (consumer side link-local address)."
  type        = string
  default     = "169.254.0.2"
}

variable "consumer_peer_ip_address" {
  description = "Peer IP address used by the consumer router's BGP peer (producer side link-local address)."
  type        = string
  default     = "169.254.0.1"
}

variable "producer_router_interface_ip_range_2" {
  description = "Link-local IP range for the producer router's second interface (BGP session, tunnel 1)."
  type        = string
  default     = "169.254.1.1/30"
}

variable "consumer_router_interface_ip_range_2" {
  description = "Link-local IP range for the consumer router's second interface (BGP session, tunnel 1)."
  type        = string
  default     = "169.254.1.2/30"
}

variable "producer_peer_ip_address_2" {
  description = "Peer IP address used by the producer router's second BGP peer (consumer side link-local address, tunnel 1)."
  type        = string
  default     = "169.254.1.2"
}

variable "consumer_peer_ip_address_2" {
  description = "Peer IP address used by the consumer router's second BGP peer (producer side link-local address, tunnel 1)."
  type        = string
  default     = "169.254.1.1"
}

#---------------------------------------------------------------
# Cloud SQL Variables
#---------------------------------------------------------------
variable "cloudsql_vpc_region" {
  description = "Region for cloud sql"
  type        = string
  default     = "us-central1"
}

variable "cloudsql_vpc_subnet_cidr" {
  description = "CIDR range for the PSC producer (PRIVATE) subnet."
  type        = string
  default     = "10.7.0.0/24"
}

#---------------------------------------------------------------
# Hub-Spoke
#---------------------------------------------------------------
variable "hub_name" {
  description = "Network Connectivity Center hub name."
  type        = string
  default     = "hub"
}

variable "hub_description" {
  description = "Description for the Network Connectivity Center hub."
  type        = string
  default     = "A sample hub"
}

#---------------------------------------------------------------
# Centralized Shared Services (Cloud DNS, SWP Egress, Google APIs PSC)
#---------------------------------------------------------------
variable "shared_services_region" {
  description = "GCP region for the shared-services VPC, Secure Web Proxy, and proxy-only subnet."
  type        = string
  default     = "us-central1"
}

variable "shared_services_subnet_cidr" {
  description = "CIDR range for the shared-services private subnet (hosts SWP frontend & Cloud DNS inbound forwarders)."
  type        = string
  default     = "10.10.0.0/24"
}

variable "shared_services_proxy_subnet_cidr" {
  description = "CIDR range (/23) for the REGIONAL_MANAGED_PROXY subnet required by Secure Web Proxy."
  type        = string
  default     = "10.129.2.0/23"
}

variable "swp_gateway_ip" {
  description = "Static internal IPv4 address (inside shared_services_subnet_cidr) assigned to the Secure Web Proxy."
  type        = string
  default     = "10.10.0.100"
}

variable "psc_google_apis_ip" {
  description = "Non-overlapping internal IPv4 address for the centralized Private Service Connect (all-apis) endpoint."
  type        = string
  default     = "10.250.0.10"
}

variable "central_dns_domain" {
  description = "Root private DNS domain hosted on shared-services-vpc and peered to all spoke VPCs."
  type        = string
  default     = "gcp.internal."
}

variable "onprem_dns_domain" {
  description = "On-premises DNS domain forwarded from Cloud DNS across the HA VPN."
  type        = string
  default     = "onprem.internal."
}

variable "onprem_dns_server_ips" {
  description = "Optional list of on-premises DNS server IPv4 addresses (reachable via HA VPN) for outbound DNS forwarding."
  type        = list(string)
  default     = []
}