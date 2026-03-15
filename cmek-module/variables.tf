# modules/gcp-cmek/variables.tf

variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "key_ring_name" {
  description = "Name of the key ring"
  type        = string
}

variable "crypto_key_name" {
  description = "Name of the crypto key"
  type        = string
}

variable "location" {
  description = "Location for the key ring (e.g., global, us-central1)"
  type        = string
  default     = "global"
}

variable "rotation_period" {
  description = "Rotation period for the key (e.g., 2592000s for 30 days)"
  type        = string
  default     = "2592000s"
}

variable "encryption_algorithm" {
  description = "Encryption algorithm to use"
  type        = string
  default     = "GOOGLE_SYMMETRIC_ENCRYPTION"
}

variable "service_accounts" {
  description = "List of service accounts that can use this key"
  type        = list(string)
  default     = []
}

variable "labels" {
  description = "Labels to apply to the key"
  type        = map(string)
  default     = {}
}

variable "env" {
  type = string
  description = "Provide the environment name."
}