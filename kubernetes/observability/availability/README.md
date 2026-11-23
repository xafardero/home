# Availability monitoring

Blackbox Exporter probes LAN services every 60 seconds. Grafana Alloy remote-writes `probe_*` metrics to the local Prometheus Service. Local Grafana provides the dashboard and availability alerting.

## Probed targets

| Name | Target | Check |
| --- | --- | --- |
| Frigate | `frigate-backend.frigate.svc.cluster.local:443/` | HTTPS 2xx (self-signed backend certificate) |
| cam1 | `192.168.0.38:554` | TCP connect |
| cam2 | `192.168.0.37:8554` | TCP connect |

## Host metrics

Grafana Alloy also scrapes `node_exporter` every 15 seconds and remote-writes CPU, memory, disk, uptime, and other host metrics to local Prometheus.

| Host | Target | Dashboard label |
| --- | --- | --- |
| main-pi | `192.168.0.15:9100` | `main-pi` |
| pi-worker-01 | `192.168.0.14:9100` | `pi-worker-01` |
| zero-three | `192.168.0.37:9100` | `zero-three` |
| xaf-SER | `192.168.0.35:9100` | `xaf-SER` |
| yi-camera | `192.168.0.38:9100` | `yi-camera` |
| NAS (AS3302T) | `192.168.0.13:9100` | `nas` |

Install or update the systemd-managed exporters before applying the Alloy configuration:

```bash
ansible-playbook -i ansible/inventory.ini ansible/pi_config.yml
```

`yi-camera` runs node_exporter from its yi-hack SD-card storage because its firmware has no Python or systemd.

Add systemd-managed devices to both `[host_metrics]` in `ansible/inventory.ini` and the `prometheus.scrape "host_metrics"` target list in `alloy-config-map.yml`. Portainer-managed devices only need the Alloy target. Each target needs a unique, stable `host` label.

## Deploy

1. Apply the monitoring namespace, Prometheus, and availability manifests:

   ```bash
   kubectl apply -f kubernetes/observability/namespace.yml
   kubectl apply -f kubernetes/observability/prometheus/
   kubectl apply -f kubernetes/observability/availability/
   kubectl get pods -n monitoring
   ```

2. Create the ignored local Grafana admin secret and deploy Grafana:

   ```bash
   cp kubernetes/observability/grafana/grafana-secret.yml.example \
     kubernetes/observability/grafana/grafana-secret.yml
   $EDITOR kubernetes/observability/grafana/grafana-secret.yml
   kubectl apply -f kubernetes/observability/grafana/
   ```

The availability alert fires after five failed probes (about five minutes) and sends a resolved Telegram notification after recovery.
