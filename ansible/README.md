# 🤖 Ansible

Configuration for hosts that live outside the Kubernetes cluster.

* `pi_config.yml` — installs `node_exporter` on the cluster's Raspberry Pi nodes (`raspberry_pis` group), scraped by the in-cluster [Prometheus](../monitoring/prometheus/).
* `grafana_cloud_metrics.yml` — ships host + Pi-hole metrics from the standalone Pi-hole Raspberry Pi (`pihole_hosts` group) to Grafana Cloud. See [pi-hole/grafana-cloud-metrics.md](../pi-hole/grafana-cloud-metrics.md) for the full walkthrough.
* `pihole_local_dns.yml` — manages private `home.xafardero.us` DNS records on the standalone Pi-hole.
* `camera_capture.yml` — on the `camera_capture_hosts` group (Raspberry Pi Zero boards with a Pi Camera), removes motionEye and publishes the camera as RTSP instead: `rpicam-vid` encodes h264 in hardware and `ffmpeg` remuxes it (no software transcoding - a Pi Zero's single core can't do that in real time) into [mediamtx](https://github.com/bluenviron/mediamtx), a native RTSP server.
* `frigate.yml` — deploys [Frigate](https://frigate.video) (NVR with object detection) on the `camera_hosts` group for live-view-only monitoring of the RTSP cameras; recording/retention is disabled. Frigate ships no native package, so this is the one playbook that installs Docker and runs a container — everything else in `ansible/` is native binaries/systemd. Requires the `community.docker` collection:
  ```bash
  ansible-galaxy collection install -r ansible/requirements.yml
  ```
  Web UI at `http://<camera_host>:8971` — Frigate generates an admin password on first boot, printed via `docker logs frigate`.

## Secrets

This repo is public, so secrets never get committed. Group vars that need real credentials live in
`group_vars/<group>/vault.yml`, which is gitignored — it only ever exists on your machine. Each such group ships a
`vault.yml.example` showing the expected keys — copy it and fill in real values:

```bash
cp ansible/group_vars/pihole_hosts/vault.yml.example ansible/group_vars/pihole_hosts/vault.yml
$EDITOR ansible/group_vars/pihole_hosts/vault.yml
```

`vault.yml` will never show up in `git status` as anything other than ignored — if it ever does, stop and check
`.gitignore` before committing.

## Running a playbook

```bash
ansible-playbook -i ansible/inventory.ini ansible/grafana_cloud_metrics.yml
```
