output "vm_public_ip" {
  value = google_compute_instance.vm.network_interface[0].access_config[0].nat_ip
}

output "vm_disk_name" {
  value = google_compute_instance.vm.boot_disk[0].source
}

output "vm_id" {
  value = google_compute_instance.vm.id
}

output "data_disks" {
  value = keys(google_compute_disk.data_disks)
}

output "self_link" {
  value = google_compute_instance.vm.self_link
}