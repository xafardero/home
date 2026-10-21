variable "grafana_url" {
  description = "Grafana Cloud stack URL, for example https://example.grafana.net"
  type        = string
  sensitive   = true
}

variable "grafana_service_account_token" {
  description = "Service-account token with dashboard provisioning permission"
  type        = string
  sensitive   = true
}

variable "prometheus_datasource_uid" {
  description = "UID of the Grafana Cloud Prometheus datasource"
  type        = string
}
