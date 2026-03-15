variable "vpc_name" {}
variable "subnets" {
  description = "Map of subnets"
  type = map(object({
    name   = string
    region = string
    cidr   = string
  }))
}

variable "firewall_rules" {
  description = "Map of firewall rules"
  type = map(object({
    direction                 = optional(string, "INGRESS")
    priority                  = optional(number, 1000)
    source_ranges             = optional(list(string), [])
    destination_ranges        = optional(list(string), [])
    source_tags               = optional(list(string), null)
    target_tags               = optional(list(string), null)
    target_service_accounts   = optional(list(string), null)
    allow_rules = optional(list(object({
      protocol = string
      ports    = list(string)
    })), [])
    deny_rules = optional(list(object({
      protocol = string
      ports    = list(string)
    })), [])
  }))
  default = {}
}

variable "tags" {
  type = map(any)
  default = {}
}

variable "env" {
  type = string
}