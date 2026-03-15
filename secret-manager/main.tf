resource "google_secret_manager_secret" "secret" {
  project   = var.project_id
  secret_id = var.secret_id

  labels = merge(
    var.labels,
    {
        env            = var.env
        owner          = "cpai"
        deployment     = "terraform"
    })

  replication {
    
    dynamic "auto" {
      for_each = var.replication_type == "automatic" ? [1] : []
      content {
        dynamic customer_managed_encryption {
          for_each = var.kms_key_name != null ? [1] : []
          content {
            kms_key_name = var.kms_key_name  
          }
        }
      }
    }

    dynamic "user_managed" {
      for_each = var.replication_type == "user-managed" ? [1] : []
      content {

        dynamic "replicas" {
          for_each = var.replica_locations
          content {
            location = replicas.value
          }
        }
      }
    }
  }
}

resource "google_secret_manager_secret_version" "secret_version" {
  secret      = google_secret_manager_secret.secret.id
  secret_data = var.secret_data
}

resource "google_secret_manager_secret_iam_binding" "binding" {
  count  = length(var.iam_members) > 0 ? 1 : 0
  secret_id = google_secret_manager_secret.secret.id
  role      = "roles/secretmanager.secretAccessor"

  members = var.iam_members
}