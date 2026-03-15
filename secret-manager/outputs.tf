output "secret_id" {
  value = google_secret_manager_secret.secret.secret_id
}

output "secret_name" {
  value = google_secret_manager_secret.secret.name
}

output "secret_version" {
  value = google_secret_manager_secret_version.secret_version.name
}