resource "google_compute_global_address" "frontend" {
  for_each = {
    for k, v in var.frontend_ips :
    k => v if v.create_static_ip
  }

  name = "${var.name}-${each.key}-ip"
  labels = merge(
    var.labels,
    {
      env = var.env
      owner          = "cpai"
      deployment     = "terraform"
    }
  )
}

resource "google_compute_global_forwarding_rule" "frontend" {
  for_each = var.frontends

  name       = "${var.name}-${each.key}"
  target     = each.value.protocol == "HTTPS" ? google_compute_target_https_proxy.https[each.key].self_link : google_compute_target_http_proxy.http[each.key].self_link
  port_range = each.value.port

  ip_address = try(
    google_compute_global_address.frontend[each.value.ip_key].address,
    null
  )
  labels = merge(
    var.labels,
    {
      env = var.env
      owner          = "cpai"
      deployment     = "terraform"
    }
  )
}

resource "google_compute_url_map" "alb" {
  for_each = var.url_maps
  name            = "${var.name}-${each.key}"
  default_service = google_compute_backend_service.backends[each.value.default_service].self_link

  dynamic "host_rule" {
    for_each = each.value.hosts != null ? each.value.hosts : {}
    content {
      hosts        = [host_rule.value.name]
      path_matcher = "matcher-${host_rule.key}"
    }
  }

  dynamic "path_matcher" {
    for_each = each.value.hosts != null ? each.value.hosts : {}
    content {
      name            = "matcher-${path_matcher.key}"
      default_service = google_compute_backend_service.backends[path_matcher.value.default_service].self_link

      dynamic path_rule {
        for_each = path_matcher.value.paths != null ? path_matcher.value.paths : []
        content {
          paths   = path_rule.value.paths
          service = google_compute_backend_service.backends[path_rule.value.service].self_link
        }
      }
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_target_http_proxy" "http" {
  for_each = {
    for k,v in var.frontends : k => v
    if v.protocol == "HTTP"
  }

  name    = "${var.name}-${each.key}-http-proxy"
  url_map = google_compute_url_map.alb[each.value.url_map_key].self_link
}

resource "google_compute_target_https_proxy" "https" {
  for_each = {
    for k,v in var.frontends : k => v
    if v.protocol == "HTTPS"
  }

  name             = "${var.name}-${each.key}-https-proxy"
  url_map          = google_compute_url_map.alb[each.value.url_map_key].self_link
  ssl_certificates = [each.value.certificate]
}

resource "google_compute_health_check" "health_checks" {
  for_each = var.health_checks

  name = "${var.name}-${each.key}"
  log_config {
    enable = each.value.log_config_enable
  }

  dynamic "http_health_check" {
    for_each = each.value.protocol == "HTTP" ? [1] : []
    content {
      port         = each.value.port
      request_path = each.value.path
    }
  }

  dynamic "https_health_check" {
    for_each = each.value.protocol == "HTTPS" ? [1] : []
    content {
      port         = each.value.port
      request_path = each.value.path
    }
  }

}

resource "google_compute_backend_service" "backends" {
  for_each = var.backends

  name        = "${var.name}-${each.key}"
  protocol    = each.value.protocol
  port_name   = each.value.port_name
  timeout_sec = 30
  enable_cdn = each.value.enable_cdn
  log_config {
    enable = each.value.is_enable_log_config
    sample_rate = each.value.is_enable_log_config ? each.value.sample_rate : null
  }

  backend {
    group = each.value.instance_group
    balancing_mode = each.value.balancing_mode

    max_utilization = each.value.max_utilization
    capacity_scaler = each.value.capacity_scaler
  }

  health_checks = [
    google_compute_health_check.health_checks[each.value.health_check].self_link
  ]
}