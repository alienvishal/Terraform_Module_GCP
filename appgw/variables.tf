variable "name" {
  type = string
}

variable "frontend_ips" {
  description = "Frontend IP configurations"
  type = map(object({
    create_static_ip = bool
    address          = optional(string)
  }))
}

variable "frontends" {
  description = "Frontend port + protocol configuration"
  type = map(object({
    ip_key      = string
    port        = number
    protocol    = string
    certificate = optional(string)
    url_map_key = string
  }))
}

variable "health_checks" {
  type = map(object({
    protocol = string
    port     = number
    path     = optional(string)
    log_config_enable = optional(bool, true)
  }))
}

variable "backends" {
  type = map(object({
    instance_group = string
    port_name      = string
    health_check   = string
    enable_cdn     = optional(bool, false)
    protocol       = optional(string, "HTTP")
    is_enable_log_config = optional(bool, false)
    sample_rate = optional(number, 1.0)
    balancing_mode = optional(string, "UTILIZATION")
    max_utilization = optional(number, 0.8)
    capacity_scaler = optional(number, 1.0)
  }))
}

variable "url_maps" {
  description = "Multiple URL maps configuration"

  type = map(object({
    default_service = string

    hosts = map(object({
      name            = string
      default_service = string

      paths = optional(list(object({
        paths   = list(string)
        service = string
      })), null)
    }))
  }))
}

variable "labels" {
  type = map(any)
  default = {}
}

variable "env" {
  type = string
}