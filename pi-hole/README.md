# Pi-hole (legacy in-cluster deployment)

These manifests deploy Pi-hole in namespace `hole`. The current Pi-hole service runs separately on the LAN; use [`../pihole-proxy/`](../pihole-proxy/README.md) for its HTTPS proxy. Do not apply this directory unless intentionally restoring the in-cluster deployment.

## Prepare persistent storage

The local persistent volumes are pinned to node `main-pi` and retain data at `/var/pihole/etc` and `/var/pihole/dnsmasq`.

```bash
sudo mkdir -p /var/pihole/etc /var/pihole/dnsmasq
```

Run that command on `main-pi`. Do not delete or replace the volumes without migrating their data.

## Create the admin-password secret

```bash
kubectl create namespace hole
kubectl -n hole create secret generic pi-hole \
  --from-file=admin-web.txt
```

The file value is the web UI password. Retrieve it only when needed:

```bash
kubectl get secret -n hole pi-hole \
  -o jsonpath='{.data.admin-web\.txt}' | base64 --decode; echo
```

## Deploy

```bash
kubectl apply -f pi-hole/
kubectl get pods -n hole
kubectl get svc -n hole
```

Use [`ansible/grafana_cloud_metrics.yml`](../ansible/grafana_cloud_metrics.yml) to send metrics from the standalone Pi-hole host to Grafana Cloud.
