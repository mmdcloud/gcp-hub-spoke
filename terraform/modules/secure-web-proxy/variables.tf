variable "project_id" {
  description = "GCP project ID for Secure Web Proxy resources."
  type        = string
}

variable "name" {
  description = "Name of the Secure Web Proxy gateway."
  type        = string
}

variable "region" {
  description = "GCP region where the Secure Web Proxy is deployed."
  type        = string
}

variable "network" {
  description = "VPC network ID/self-link where the SWP gateway is attached."
  type        = string
}

variable "subnetwork" {
  description = "Private subnetwork ID/self-link from which the SWP gateway allocates its frontend IP."
  type        = string
}

variable "ports" {
  description = "Ports on which the Secure Web Proxy listens."
  type        = list(number)
  default     = [8080]
}

variable "addresses" {
  description = "Optional static IPv4 addresses (within var.subnetwork) assigned to the gateway."
  type        = list(string)
  default     = null
}

variable "allow_global_access" {
  description = "Allow clients from any GCP region (across NCC spokes) to connect to this SWP gateway."
  type        = bool
  default     = true
}

variable "routing_mode" {
  description = "Gateway routing mode: EXPLICIT_ROUTING_MODE or NEXT_HOP_ROUTING_MODE."
  type        = string
  default     = "EXPLICIT_ROUTING_MODE"

  validation {
    condition     = contains(["EXPLICIT_ROUTING_MODE", "NEXT_HOP_ROUTING_MODE"], var.routing_mode)
    error_message = "routing_mode must be EXPLICIT_ROUTING_MODE or NEXT_HOP_ROUTING_MODE."
  }
}

variable "scope" {
  description = "Optional scope identifier for the gateway."
  type        = string
  default     = null
}

variable "certificate_urls" {
  description = "Certificate Manager certificate URLs (required when listening on port 443 with TLS termination)."
  type        = list(string)
  default     = null
}

variable "gateway_description" {
  description = "Description for the Secure Web Proxy gateway."
  type        = string
  default     = "Centralized Secure Web Proxy egress gateway"
}

variable "policy_description" {
  description = "Description for the Gateway Security Policy."
  type        = string
  default     = "Centralized egress URL/host security policy"
}

variable "delete_swg_autogen_router_on_destroy" {
  description = "Delete auto-generated SWG router when destroying the gateway."
  type        = bool
  default     = true
}

variable "labels" {
  description = "Labels applied to the Secure Web Proxy gateway."
  type        = map(string)
  default     = {}
}

variable "rules" {
  description = "Map of Gateway Security Policy rules (CEL session/application matchers)."
  type = map(object({
    priority               = number
    basic_profile          = string
    session_matcher        = string
    application_matcher    = optional(string)
    enabled                = optional(bool, true)
    tls_inspection_enabled = optional(bool, false)
    description            = optional(string, "")
  }))
  default = {}
}
