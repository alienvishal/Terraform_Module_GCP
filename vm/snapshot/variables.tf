variable "policy_name" {
  type = string
  description = "Provide the Policy name"
}

variable "region" {
  type = string
  description = "Provide the region"
}

variable "snapshot_schedule_type" {
  type = string
  description = "Type of snapshot schedule: hourly | daily | weekly"
}

variable "hourly_config" {
  type = object({
    hours_in_cycle = number
    start_time     = string
  })
  default = null
}

variable "daily_config" {
  type = object({
    days_in_cycle = number
    start_time    = string
  })
  default = null
}

variable "weekly_config" {
  type = object({
    day        = string
    start_time = string
  })
  default = null
}

variable "max_retention_days" {
  type = number
  description = "Provide the max retention days"
  default = 7
}

variable "on_source_disk_delete" {
  type = string
  default = "KEEP_AUTO_SNAPSHOTS"
}

variable "storage_location" {
  type = string
  description = "Provide the storage location e.g. us"
}