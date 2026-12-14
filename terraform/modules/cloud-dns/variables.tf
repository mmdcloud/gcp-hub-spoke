variable "project_id" {
  description = "GCP project ID where Cloud DNS resources will be created."
  type        = string
}

variable "private_zones" {
  description = "Map of authoritative private DNS zones and their resource records."
  type = map(object({
    dns_name         = string
    description      = optional(string, "Private DNS zone")
    visible_networks = list(string)
    enable_logging   = optional(bool, true)
    records = optional(list(object({
      name    = string
      type    = string
      ttl     = optional(number, 300)
      rrdatas = list(string)
    })), [])
  }))
  default = {}
}

variable "peering_zones" {
  description = "Map of Cloud DNS peering zones allowing spoke VPCs to resolve zones hosted in a target VPC."
  type = map(object({
    dns_name         = string
    description      = optional(string, "Cloud DNS peering zone")
    visible_networks = list(string)
    target_network   = string
  }))
  default = {}
}

variable "forwarding_zones" {
  description = "Map of outbound DNS forwarding zones targeting external/on-premises resolvers."
  type = map(object({
    dns_name         = string
    description      = optional(string, "Outbound DNS forwarding zone")
    visible_networks = list(string)
    target_name_servers = list(object({
      ipv4_address    = string
      forwarding_path = optional(string, "private")
    }))
  }))
  default = {}
}

variable "inbound_policies" {
  description = "Map of Cloud DNS server policies (e.g. inbound forwarding for hybrid networks)."
  type = map(object({
    description               = optional(string, "Cloud DNS server policy")
    enable_inbound_forwarding = optional(bool, true)
    enable_logging            = optional(bool, true)
    networks                  = list(string)
  }))
  default = {}
}
