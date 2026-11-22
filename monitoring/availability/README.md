# Availability monitoring

Blackbox Exporter probes LAN services every 60 seconds. Grafana Alloy remote-writes `probe_*` metrics to Grafana Cloud. Alerting Terraform is in [`../../grafana/availability-alerting`](../../grafana/availability-alerting/README.md).

## Probed targets

| Name | Target | Check |
| --- | --- | --- |
| Frigate | `frigate-backend.frigate.svc.cluster.local:443/` | HTTPS 2xx (self-signed backend certificate) |
| cam1 | `192.168.0.38:554` | TCP connect |
| cam2 | `192.168.0.37:8554` | TCP connect |

## Host metrics

Grafana Alloy also scrapes `node_exporter` every 15 seconds and remote-writes
CPU, memory, disk, uptime, and other host metrics to Grafana Cloud.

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

`yi-camera` runs node_exporter from its yi-hack SD-card storage because its
firmware has no Python or systemd.

Add systemd-managed devices to both `[host_metrics]` in `ansible/inventory.ini`
and the `prometheus.scrape "host_metrics"` target list in `alloy-config-map.yml`.
Portainer-managed devices only need the Alloy target. Each target needs a unique,
stable `host` label.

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
