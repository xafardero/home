# This resource owns Grafana's complete notification-policy tree. Before the
# first apply, import the existing policy and retain any existing routes.
resource "grafana_notification_policy" "root" {
  count = var.manage_notification_policy ? 1 : 0

  # Keep this equal to the pre-existing root receiver when importing the
  # policy tree; do not route unrelated alerts to Telegram by accident.
  contact_point   = var.default_contact_point
  group_by        = ["grafana_folder", "alertname"]
  group_wait      = "30s"
  group_interval  = "5m"
  repeat_interval = "4h"

  policy {
    matcher {
      label = "alert_group"
      match = "="
      value = "availability"
    }
    contact_point   = grafana_contact_point.telegram.name
    group_by        = ["alertname", "instance"]
    group_wait      = "30s"
    group_interval  = "5m"
    repeat_interval = "4h"
  }
}
