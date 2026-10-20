resource "grafana_contact_point" "telegram" {
  name = "home-lab-telegram"

  telegram {
    token   = var.telegram_bot_token
    chat_id = var.telegram_chat_id
    message = <<-EOT
      {{ .Status | toUpper }}: {{ .CommonLabels.alertname }}
      {{ range .Alerts -}}
      {{ .Labels.instance }} — {{ .Annotations.summary }}
      {{ end }}
    EOT
  }
}
