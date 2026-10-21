# Ansible host configuration

Playbooks here configure machines outside Kubernetes. Inventory groups and their targets are in `inventory.ini`.

| Playbook | Target group | Purpose |
| --- | --- | --- |
| `pi_config.yml` | `host_metrics` | Install node_exporter on hosts whose metrics are sent to Grafana Cloud. |
| `remove_pihole_grafana_metrics.yml` | `pihole_hosts` | Stop Pi-hole metrics shipping to Grafana Cloud. |
| `pihole_local_dns.yml` | `pihole_hosts` | Manage LAN-only Pi-hole DNS records. |
| `camera_capture.yml` | `camera_capture_hosts` | Publish Pi Camera video as RTSP through mediamtx. |
| `frigate.yml` | `camera_hosts` | Run Frigate in Docker for live-view monitoring. |

## Run a playbook

```bash
ansible-playbook -i ansible/inventory.ini ansible/<playbook>.yml
```

Install the Docker collection before running `frigate.yml`:

```bash
ansible-galaxy collection install -r ansible/requirements.yml
```

Frigate's web UI is at `http://<camera-host>:8971`. Get its generated first-boot admin password with `docker logs frigate` on that host.
