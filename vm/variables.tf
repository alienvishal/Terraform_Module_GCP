variable "region" {
  type = string
}

variable "zone" {
  type = string
  default = null
}

variable "vm_name" {
  type = string
}

variable "subnet_id" {
    type = string
}

variable "machine_type" {
  type = string
}

variable "ssh_user" {
  type = string
}

variable "ssh_public_key" {
  type = string
}

variable "tags" {
  type = list(string)
  default = []
}

variable "ssh_private_key" {
  type = string
}

variable "pip_name" {
  type = string
}

variable "env" {
  type = string
}

variable "auto_shutdown" {
  type = string
  default = "false"
}

variable "auto_start" {
  type = string
  default = "false"
}

variable "data_disks" {
  description = "List of data disks"
  type = list(object({
    name = string
    size = number
    type = string
  }))
  default = []
}

variable "snapshot_policy_name" {
  type = string
  description = "Provide the snapshot policy name"
  default = null
}

variable "snapshot_boot_disk" {
  description = "Attach snapshot policy to boot disk"
  type        = bool
  default     = false
}

variable "snapshot_data_disks" {
  description = "Attach snapshot policy to data disks"
  type        = bool
  default     = false
}

variable "crypto_key_id" {
  type = string
  description = "Provide the Crypto Key ID"
  default = null
}

variable "is_data_disk_encypted" {
  type = bool
  description = "Do you want to encrypt data disk"
  default = false
}

variable "is_os_disk_encypted" {
  type = bool
  description = "Do you want to encrypt os disk"
  default = false
}

variable "labels" {
  type = map(any)
  default = {}
}

variable "os_disk" {
  type = object({
    image = string
    size = number
    type = string
  })
  description = "Provide the OS disk configuration"
}

variable "project_id" {
  type = string
}

variable "is_managed_identity" {
  type = bool
  description = "Is managed identity require?"
  default = false
}

variable "iam_roles" {
  type = list(string)
  description = "Provide the IAM roles for the service account"
  default = ["roles/secretmanager.secretAccessor"]
}

variable "sa_scopes" {
  type = list(string)
  description = "Provide the scopes for the service account"
  default = ["cloud-platform"]
}
