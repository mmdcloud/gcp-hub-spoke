locals {
  flattened_records = {
    for item in flatten([
      for zone_key, zone in var.private_zones : [
        for rec in zone.records : {
          key      = "${zone_key}/${rec.name}/${rec.type}"
          zone_key = zone_key
          name     = rec.name
          type     = rec.type
          ttl      = rec.ttl
          rrdatas  = rec.rrdatas
        }
      ]
    ]) : item.key => item
  }
}

# ------------------------------------------------------------------------------
# Authoritative Private DNS Zones (hosted in the central shared-services VPC)
# ------------------------------------------------------------------------------
resource "google_dns_managed_zone" "private" {
  for_each = var.private_zones

  project     = var.project_id
  name        = each.key
  dns_name    = each.value.dns_name
  description = each.value.description
  visibility  = "private"

  private_visibility_config {
    dynamic "networks" {
      for_each = each.value.visible_networks
      content {
        network_url = networks.value
      }
    }
  }

  cloud_logging_config {
    enable_logging = each.value.enable_logging
  }
}

resource "google_dns_record_set" "records" {
  for_each = local.flattened_records

  project      = var.project_id
  managed_zone = google_dns_managed_zone.private[each.value.zone_key].name
  name         = each.value.name
  type         = each.value.type
  ttl          = each.value.ttl
  rrdatas      = each.value.rrdatas
}

# ------------------------------------------------------------------------------
# Cloud DNS Peering Zones (attach to spoke VPCs -> target central hub VPC)
# ------------------------------------------------------------------------------
resource "google_dns_managed_zone" "peering" {
  for_each = var.peering_zones

  project     = var.project_id
  name        = each.key
  dns_name    = each.value.dns_name
  description = each.value.description
  visibility  = "private"

  private_visibility_config {
    dynamic "networks" {
      for_each = each.value.visible_networks
      content {
        network_url = networks.value
      }
    }
  }

  peering_config {
    target_network {
      network_url = each.value.target_network
    }
  }
}

# ------------------------------------------------------------------------------
# Outbound DNS Forwarding Zones (GCP -> on-prem / external DNS over VPN)
# ------------------------------------------------------------------------------
resource "google_dns_managed_zone" "forwarding" {
  for_each = var.forwarding_zones

  project     = var.project_id
  name        = each.key
  dns_name    = each.value.dns_name
  description = each.value.description
  visibility  = "private"

  private_visibility_config {
    dynamic "networks" {
      for_each = each.value.visible_networks
      content {
        network_url = networks.value
      }
    }
  }

  forwarding_config {
    dynamic "target_name_servers" {
      for_each = each.value.target_name_servers
      content {
        ipv4_address    = target_name_servers.value.ipv4_address
        forwarding_path = target_name_servers.value.forwarding_path
      }
    }
  }
}

# ------------------------------------------------------------------------------
# Inbound DNS Policies (exposes Cloud DNS forwarder IPs to hybrid VPN peers)
# ------------------------------------------------------------------------------
resource "google_dns_policy" "inbound" {
  for_each = var.inbound_policies

  project                   = var.project_id
  name                      = each.key
  description               = each.value.description
  enable_inbound_forwarding = each.value.enable_inbound_forwarding
  enable_logging            = each.value.enable_logging

  dynamic "networks" {
    for_each = each.value.networks
    content {
      network_url = networks.value
    }
  }
}
