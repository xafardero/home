resource "grafana_folder" "host_metrics" {
  title = "Home Lab"
}

resource "grafana_dashboard" "host_metrics" {
  folder = grafana_folder.host_metrics.id
  config_json = jsonencode({
    title         = "Raspberry Pi health"
    uid           = "home-lab-host-metrics"
    schemaVersion = 39
    timezone      = "browser"
    refresh       = "30s"
    time          = { from = "now-6h", to = "now" }
    tags          = ["home-lab", "hosts"]
    templating = {
      list = [
        {
          name       = "host"
          label      = "Device"
          type       = "query"
          datasource = { type = "prometheus", uid = var.prometheus_datasource_uid }
          definition = "label_values(node_uname_info, host)"
          query      = "label_values(node_uname_info, host)"
          includeAll = true
          multi      = true
          allValue   = ".*"
          current    = { selected = true, text = "All", value = "$__all" }
        },
      ]
    }
    panels = [
      {
        id      = 1
        type    = "text"
        title   = "How to read this dashboard"
        gridPos = { h = 4, w = 24, x = 0, y = 0 }
        options = {
          mode    = "markdown"
          content = "## Raspberry Pi health\n\nUse **Device** above to show one Pi or both. The large gauges show **current** usage: green is healthy, orange needs attention, and red is urgent. The charts below show the last six hours. Disk figures cover each Pi's root (`/`) storage."
        }
      },
      {
        id          = 2
        type        = "gauge"
        title       = "CPU in use now"
        description = "Percent of CPU currently busy. Sustained values above 90% mean the Pi is under heavy load."
        gridPos     = { h = 10, w = 8, x = 0, y = 4 }
        datasource  = { type = "prometheus", uid = var.prometheus_datasource_uid }
        targets = [{
          refId        = "A"
          expr         = "100 * (1 - avg by (host) (rate(node_cpu_seconds_total{host!=\"\", host=~\"$host\", mode=\"idle\"}[5m])))"
          legendFormat = "{{host}}"
        }]
        options = { reduceOptions = { calcs = ["lastNotNull"], values = false }, orientation = "auto", showThresholdLabels = true, showThresholdMarkers = true }
        fieldConfig = {
          defaults = {
            unit       = "percent"
            decimals   = 1
            min        = 0
            max        = 100
            thresholds = { mode = "absolute", steps = [{ color = "green", value = null }, { color = "orange", value = 70 }, { color = "red", value = 90 }] }
          }
          overrides = []
        }
      },
      {
        id          = 3
        type        = "gauge"
        title       = "Memory in use now"
        description = "Percent of RAM in use. Sustained values above 90% can make a Pi slow or unstable."
        gridPos     = { h = 10, w = 8, x = 8, y = 4 }
        datasource  = { type = "prometheus", uid = var.prometheus_datasource_uid }
        targets = [{
          refId        = "A"
          expr         = "100 * (1 - (node_memory_MemAvailable_bytes{host!=\"\", host=~\"$host\"} / node_memory_MemTotal_bytes{host!=\"\", host=~\"$host\"}))"
          legendFormat = "{{host}}"
        }]
        options = { reduceOptions = { calcs = ["lastNotNull"], values = false }, orientation = "auto", showThresholdLabels = true, showThresholdMarkers = true }
        fieldConfig = {
          defaults = {
            unit       = "percent"
            decimals   = 1
            min        = 0
            max        = 100
            thresholds = { mode = "absolute", steps = [{ color = "green", value = null }, { color = "orange", value = 70 }, { color = "red", value = 90 }] }
          }
          overrides = []
        }
      },
      {
        id          = 4
        type        = "gauge"
        title       = "Root disk in use now"
        description = "Percent of the Pi's main storage disk that is used. Free space is shown below."
        gridPos     = { h = 10, w = 8, x = 16, y = 4 }
        datasource  = { type = "prometheus", uid = var.prometheus_datasource_uid }
        targets = [{
          refId        = "A"
          expr         = "100 * (1 - (node_filesystem_avail_bytes{host!=\"\", host=~\"$host\", mountpoint=\"/\", fstype!~\"tmpfs|overlay\"} / node_filesystem_size_bytes{host!=\"\", host=~\"$host\", mountpoint=\"/\", fstype!~\"tmpfs|overlay\"}))"
          legendFormat = "{{host}}"
        }]
        options = { reduceOptions = { calcs = ["lastNotNull"], values = false }, orientation = "auto", showThresholdLabels = true, showThresholdMarkers = true }
        fieldConfig = {
          defaults = {
            unit       = "percent"
            decimals   = 1
            min        = 0
            max        = 100
            thresholds = { mode = "absolute", steps = [{ color = "green", value = null }, { color = "orange", value = 75 }, { color = "red", value = 90 }] }
          }
          overrides = []
        }
      },
      {
        id          = 5
        type        = "stat"
        title       = "Free root-disk space"
        description = "Available space on the main (`/`) storage disk."
        gridPos     = { h = 8, w = 8, x = 0, y = 14 }
        datasource  = { type = "prometheus", uid = var.prometheus_datasource_uid }
        targets = [{
          refId        = "A"
          expr         = "sum by (host) (node_filesystem_avail_bytes{host!=\"\", host=~\"$host\", mountpoint=\"/\", fstype!~\"tmpfs|overlay\"})"
          legendFormat = "{{host}}"
        }]
        options     = { reduceOptions = { calcs = ["lastNotNull"], values = false }, orientation = "auto", textMode = "auto", colorMode = "background" }
        fieldConfig = { defaults = { unit = "bytes", decimals = 1 }, overrides = [] }
      },
      {
        id          = 6
        type        = "stat"
        title       = "Time since last restart"
        description = "How long each Pi has been running without a reboot."
        gridPos     = { h = 8, w = 8, x = 8, y = 14 }
        datasource  = { type = "prometheus", uid = var.prometheus_datasource_uid }
        targets = [{
          refId        = "A"
          expr         = "time() - node_boot_time_seconds{host!=\"\", host=~\"$host\"}"
          legendFormat = "{{host}}"
        }]
        options     = { reduceOptions = { calcs = ["lastNotNull"], values = false }, orientation = "auto", textMode = "auto" }
        fieldConfig = { defaults = { unit = "s", decimals = 0 }, overrides = [] }
      },
      {
        id          = 7
        type        = "stat"
        title       = "Load right now"
        description = "How many tasks are waiting for CPU or disk. Compare it with the Pi's CPU-core count; sustained high values suggest it is busy."
        gridPos     = { h = 8, w = 8, x = 16, y = 14 }
        datasource  = { type = "prometheus", uid = var.prometheus_datasource_uid }
        targets = [{
          refId        = "A"
          expr         = "node_load1{host!=\"\", host=~\"$host\"}"
          legendFormat = "{{host}}"
        }]
        options     = { reduceOptions = { calcs = ["lastNotNull"], values = false }, orientation = "auto", textMode = "auto" }
        fieldConfig = { defaults = { decimals = 2 }, overrides = [] }
      },
      {
        id          = 8
        type        = "timeseries"
        title       = "CPU use over time"
        description = "Higher lines mean the Pi is doing more work."
        gridPos     = { h = 10, w = 12, x = 0, y = 22 }
        datasource  = { type = "prometheus", uid = var.prometheus_datasource_uid }
        targets = [{
          refId        = "A"
          expr         = "100 * (1 - avg by (host) (rate(node_cpu_seconds_total{host!=\"\", host=~\"$host\", mode=\"idle\"}[5m])))"
          legendFormat = "{{host}}"
        }]
        options     = { legend = { displayMode = "list", placement = "bottom", showLegend = true }, tooltip = { mode = "multi", sort = "desc" } }
        fieldConfig = { defaults = { unit = "percent", min = 0, max = 100, thresholds = { mode = "absolute", steps = [{ color = "green", value = null }, { color = "orange", value = 70 }, { color = "red", value = 90 }] } }, overrides = [] }
      },
      {
        id          = 9
        type        = "timeseries"
        title       = "Memory use over time"
        description = "Higher lines mean less RAM is available."
        gridPos     = { h = 10, w = 12, x = 12, y = 22 }
        datasource  = { type = "prometheus", uid = var.prometheus_datasource_uid }
        targets = [{
          refId        = "A"
          expr         = "100 * (1 - (node_memory_MemAvailable_bytes{host!=\"\", host=~\"$host\"} / node_memory_MemTotal_bytes{host!=\"\", host=~\"$host\"}))"
          legendFormat = "{{host}}"
        }]
        options     = { legend = { displayMode = "list", placement = "bottom", showLegend = true }, tooltip = { mode = "multi", sort = "desc" } }
        fieldConfig = { defaults = { unit = "percent", min = 0, max = 100, thresholds = { mode = "absolute", steps = [{ color = "green", value = null }, { color = "orange", value = 70 }, { color = "red", value = 90 }] } }, overrides = [] }
      },
      {
        id          = 10
        type        = "timeseries"
        title       = "Root-disk use over time"
        description = "A steadily rising line means the Pi's main storage is filling up."
        gridPos     = { h = 10, w = 12, x = 0, y = 32 }
        datasource  = { type = "prometheus", uid = var.prometheus_datasource_uid }
        targets = [{
          refId        = "A"
          expr         = "100 * (1 - (node_filesystem_avail_bytes{host!=\"\", host=~\"$host\", mountpoint=\"/\", fstype!~\"tmpfs|overlay\"} / node_filesystem_size_bytes{host!=\"\", host=~\"$host\", mountpoint=\"/\", fstype!~\"tmpfs|overlay\"}))"
          legendFormat = "{{host}}"
        }]
        options     = { legend = { displayMode = "list", placement = "bottom", showLegend = true }, tooltip = { mode = "multi", sort = "desc" } }
        fieldConfig = { defaults = { unit = "percent", min = 0, max = 100, thresholds = { mode = "absolute", steps = [{ color = "green", value = null }, { color = "orange", value = 75 }, { color = "red", value = 90 }] } }, overrides = [] }
      },
      {
        id          = 11
        type        = "timeseries"
        title       = "Load over time"
        description = "This rises when work waits for CPU or disk. Short spikes are normal; a sustained high line means the Pi is busy."
        gridPos     = { h = 10, w = 12, x = 12, y = 32 }
        datasource  = { type = "prometheus", uid = var.prometheus_datasource_uid }
        targets = [{
          refId        = "A"
          expr         = "node_load1{host!=\"\", host=~\"$host\"}"
          legendFormat = "{{host}}"
        }]
        options     = { legend = { displayMode = "list", placement = "bottom", showLegend = true }, tooltip = { mode = "multi", sort = "desc" } }
        fieldConfig = { defaults = { decimals = 2, min = 0 }, overrides = [] }
      },
    ]
  })
}
