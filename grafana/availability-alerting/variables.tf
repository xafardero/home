variable "grafana_url" {
  description = "Grafana Cloud stack URL, for example https://example.grafana.net"
  type        = string
  sensitive   = true
}

variable "grafana_service_account_token" {
  description = "Grafana service-account token with alerting provisioning permissions"
  type        = string
  sensitive   = true
}

variable "prometheus_datasource_uid" {
  description = "UID of the Grafana Cloud Prometheus datasource"
  type        = string
}

variable "telegram_bot_token" {
  description = "Telegram bot token; keep only in the ignored terraform.tfvars file"
  type        = string
  sensitive   = true
}

variable "telegram_chat_id" {
  description = "Numeric private Telegram chat or group ID"
  type        = string
  sensitive   = true
}

variable "manage_notification_policy" {
  description = "Set true only after importing and preserving the existing policy tree"
  type        = bool
  default     = false
}

variable "default_contact_point" {
  description = "Existing root notification contact point; required only when managing the policy tree"
  type        = string
  default     = ""
}
