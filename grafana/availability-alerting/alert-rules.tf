resource "grafana_folder" "availability" {
  title = "Home Lab Availability"
}

resource "grafana_rule_group" "availability" {
  name             = "availability-probes"
  folder_uid       = grafana_folder.availability.uid
  interval_seconds = 60

  rule {
    name           = "Home lab target is down"
    condition      = "B"
    for            = "5m"
    no_data_state  = "Alerting"
    exec_err_state = "Error"

    labels = {
      alert_group = "availability"
      severity    = "critical"
    }

    annotations = {
      summary     = "{{ $labels.instance }} has been unreachable for 5 minutes"
      runbook_url = "https://github.com/xafardero/home/tree/main/monitoring/availability"
    }

    data {
      ref_id         = "A"
      query_type     = ""
      datasource_uid = var.prometheus_datasource_uid

      relative_time_range {
        from = 600
        to   = 0
      }

      model = jsonencode({
        datasource = {
          type = "prometheus"
          uid  = var.prometheus_datasource_uid
        }
        editorMode    = "code"
        expr          = "probe_success{job=\"availability\"}"
        instant       = true
        interval      = ""
        intervalMs    = 1000
        legendFormat  = "{{instance}}"
        maxDataPoints = 43200
        range         = false
        refId         = "A"
      })
    }

    data {
      ref_id         = "B"
      query_type     = ""
      datasource_uid = "__expr__"

      relative_time_range {
        from = 0
        to   = 0
      }

      model = jsonencode({
        conditions = [{
          evaluator = {
            params = [1]
            type   = "lt"
          }
          operator = { type = "and" }
          query    = { params = ["B"] }
          reducer  = { params = [], type = "last" }
          type     = "query"
        }]
        datasource = {
          type = "__expr__"
          uid  = "__expr__"
        }
        expression = "A"
        refId      = "B"
        type       = "threshold"
      })
    }
  }
}
