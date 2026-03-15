output "frontend_ips" {
  value = {
    for k, v in google_compute_global_address.frontend :
    k => v.address
  }
}