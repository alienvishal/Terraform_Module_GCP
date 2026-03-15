# modules/gcp-cmek/main.tf

resource "google_kms_key_ring" "main" {
  name     = var.key_ring_name
  location = var.location
  project  = var.project_id
}

resource "google_kms_crypto_key" "key" {
  name            = var.crypto_key_name
  key_ring        = google_kms_key_ring.main.id
  rotation_period = var.rotation_period
  purpose         = "ENCRYPT_DECRYPT"
  
  version_template {
    algorithm = var.encryption_algorithm
  }

  labels = merge(var.labels,{
    env            = var.env
    owner          = "cpai"
    deployment     = "terraform"
  })
}

# IAM binding for service accounts that need access
resource "google_kms_crypto_key_iam_binding" "crypto_key_users" {
  for_each      = toset(var.service_accounts)
  crypto_key_id = google_kms_crypto_key.key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  members       = ["serviceAccount:${each.value}"]
}

# Enable the KMS API
resource "google_project_service" "kms" {
  project = var.project_id
  service = "cloudkms.googleapis.com"
}