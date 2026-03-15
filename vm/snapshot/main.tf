resource "google_compute_resource_policy" "snapshot_policy" {
  name   = var.policy_name
  region = var.region

  snapshot_schedule_policy {
    schedule {
        # 🔹 Hourly
        dynamic hourly_schedule {
            for_each = var.snapshot_schedule_type == "hourly" ? [var.hourly_config] : []
            content {
                hours_in_cycle = hourly_schedule.value.hours_in_cycle
                start_time     = hourly_schedule.value.start_time
            }
        }
        # 🔹 Daily
        dynamic "daily_schedule" {
            for_each = var.snapshot_schedule_type == "daily" ? [var.daily_config] : []
            content {
            days_in_cycle = daily_schedule.value.days_in_cycle
            start_time    = daily_schedule.value.start_time
            }
        }

      # 🔹 Weekly
      dynamic "weekly_schedule" {
        for_each = var.snapshot_schedule_type == "weekly" ? [var.weekly_config] : []
        content {
            day_of_weeks {
                day        = weekly_schedule.value.day
                start_time = weekly_schedule.value.start_time
            }
        }
      }
    }

    retention_policy {
      max_retention_days    = var.max_retention_days
      on_source_disk_delete = var.on_source_disk_delete
    }

    snapshot_properties {
      guest_flush       = true
      storage_locations = [var.storage_location]
    }
  }
}