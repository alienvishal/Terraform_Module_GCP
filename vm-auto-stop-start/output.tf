
output "scheduler_job_name" {
  value = google_cloud_scheduler_job.shutdown_job.name
}