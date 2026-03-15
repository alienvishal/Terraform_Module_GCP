variable "autostop_schedule" {
  type        = string
  default     = "0 22 * * 1-5" # 10 PM IST From Monday to Friday
}

variable "time_zone" {
  type        = string
  default     = "Asia/Calcutta"
}

variable "autostart_schedule" {
  type = string
  default = "0 10 * * 1-5" # 11 AM IST From Monday to Friday
}

variable "region" {
  type = string
  default = "us-central1"
}

variable "env" {
  type = string
}

variable "labels" {
  type = map(any)
  default = {}
}

variable "service_account" {
  type = string
  description = "Provide the service account email"
}