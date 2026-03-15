resource "google_cloud_run_v2_job" "vm_shutdown" {
  name = "vm-auto-shutdown"
  location = var.region
  labels = merge(
    var.labels,
    {
      env            = var.env
      owner          = "cpai"
      deployment     = "terraform"
    })
  template {
    template {
      containers {
        image = "gcr.io/google.com/cloudsdktool/cloud-sdk:slim"
        command = ["bash", "-c"]
        args = [
          <<-EOT
           gcloud compute instances list \
            --filter="labels.auto-shutdown=true" \
            --format="value(name,zone)" | \
          while read -r name zone; do
            gcloud compute instances stop "$name" --zone="$zone" --quiet
          done
          EOT
        ]
      }
      service_account = var.service_account
    }
  }
}

resource "google_cloud_run_v2_job" "vm_startup" {
  name = "vm-auto-startup"
  location = var.region
  labels = merge(
    var.labels,
    {
      env            = var.env
      owner          = "cpai"
    })
  template {
    template {
      containers {
        image = "gcr.io/google.com/cloudsdktool/cloud-sdk:slim"
        command = ["bash", "-c"]
        args = [
          <<-EOT
           gcloud compute instances list \
            --filter="labels.auto-start=true" \
            --format="value(name,zone)" | \
          while read -r name zone; do
            gcloud compute instances start "$name" --zone="$zone" --quiet
          done
          EOT
        ]
      }
      service_account = var.service_account
    }
  }
}

resource "google_cloud_scheduler_job" "startup_job" {
  name      = "vm-auto-startup-job"
  region    = var.region 
  schedule  = var.autostart_schedule
  time_zone = var.time_zone

  http_target {
    uri         = "https://run.googleapis.com/v2/projects/generative-ai-391016/locations/${var.region}/jobs/${google_cloud_run_v2_job.vm_startup.name}:run"
    http_method = "POST"

    oauth_token {
      service_account_email = var.service_account
      scope = "https://www.googleapis.com/auth/cloud-platform"
    }
  }
}

resource "google_cloud_scheduler_job" "shutdown_job" {
  name      = "vm-auto-shutdown-job"
  region    = var.region 
  schedule  = var.autostop_schedule
  time_zone = var.time_zone

  http_target {
    uri         = "https://run.googleapis.com/v2/projects/generative-ai-391016/locations/${var.region}/jobs/${google_cloud_run_v2_job.vm_shutdown.name}:run"
    http_method = "POST"

    oauth_token {
      service_account_email = var.service_account
      scope = "https://www.googleapis.com/auth/cloud-platform"
    }
  }
}