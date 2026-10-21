# Availability monitoring

Blackbox Exporter probes LAN services every 60 seconds. Grafana Alloy remote-writes `probe_*` metrics to Grafana Cloud. Alerting Terraform is in [`../../grafana/availability-alerting`](../../grafana/availability-alerting/README.md).

## Probed targets

| Name | Target | Check |
| --- | --- | --- |
| Pi-hole | `192.168.0.15:8880/admin/` | HTTP 2xx |
| Frigate | `192.168.0.35:8971/` | HTTP 2xx |
| cam1 | `192.168.0.38:554` | TCP connect |
| cam2 | `192.168.0.37:8554` | TCP connect |

## Host metrics

Grafana Alloy also scrapes `node_exporter` every 15 seconds and remote-writes
CPU, memory, disk, uptime, and other host metrics to Grafana Cloud.

| Host | Target | Dashboard label |
| --- | --- | --- |
| main-pi | `192.168.0.15:9100` | `main-pi` |
| zero-three | `192.168.0.37:9100` | `zero-three` |

Install or update the exporters before applying the Alloy configuration:

```bash
ansible-playbook -i ansible/inventory.ini ansible/pi_config.yml
```

Add later devices to both `[host_metrics]` in `ansible/inventory.ini` and the
`prometheus.scrape "host_metrics"` target list in `alloy-config-map.yml`.
Each target needs a unique, stable `host` label.

## Deploy

1. Create the ignored Grafana Cloud secret from the example:

   ```bash
   cp monitoring/availability/grafana-cloud-secret.yml.example \
     monitoring/availability/grafana-cloud-secret.yml
   $EDITOR monitoring/availability/grafana-cloud-secret.yml
   ```

2. Apply the monitoring namespace and manifests:

   ```bash
   kubectl apply -f monitoring/namespace.yaml
   kubectl apply -f monitoring/availability/
   kubectl get pods -n monitoring
   ```

3. Provision Grafana alerting with the Terraform directory above.

An alert fires after five failed probes (about five minutes) and sends a resolved Telegram notification after recovery.
