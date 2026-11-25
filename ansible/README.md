# Ansible host configuration

Playbooks here configure machines outside Kubernetes. Inventory groups and their targets are in `inventory.ini`.

| Playbook | Target group | Purpose |
| --- | --- | --- |
| `pi_config.yml` | `host_metrics` | Install node_exporter on hosts scraped by in-cluster Grafana Alloy. |
| `remove_pihole_grafana_metrics.yml` | `pihole_hosts` | Stop Pi-hole metrics shipping to Grafana Cloud. |
| `pihole_local_dns.yml` | `pihole_hosts` | Manage LAN-only Pi-hole DNS records. |
| `camera_capture.yml` | `camera_capture_hosts` | Publish Pi Camera video as RTSP through mediamtx. |
| `herdr.yml` | `herdr_hosts` | Install the pinned Herdr TUI binary for SSH remote sessions. |

## Run a playbook

```bash
ansible-playbook -i ansible/inventory.ini ansible/<playbook>.yml
```

Connect from another PC with Herdr installed:

```bash
herdr --remote xaf@pi-worker-01
```

Frigate runs in Kubernetes; its manifests are in `kubernetes/apps/frigate/`.
