variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "secret_id" {
  description = "Secret name"
  type        = string
}

variable "secret_data" {
  description = "Secret value"
  type        = string
  sensitive   = true
}

variable "labels" {
  description = "Labels for secret"
  type        = map(string)
  default     = {}
}

variable "replication_type" {
  description = "Replication type (automatic or user-managed)"
  type        = string
  default     = "automatic"
}

variable "replica_locations" {
  description = "Locations for user-managed replication"
  type        = list(string)
  default     = []
}

variable "iam_members" {
  description = "IAM members for accessing secret"
  type        = list(string)
  default     = []
}

variable "env" {
  type = string
}

variable "kms_key_name" {
  description = "KMS key name for customer-managed encryption (if replication_type is automatic)"
  type        = string
  default     = null
}