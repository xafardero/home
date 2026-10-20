# 🏠 homarr

Homelab dashboard (`ghcr.io/homarr-labs/homarr`), served at `https://homarr.xafardero.us`.

- `helm-chart.yml` installs the upstream OCI chart through k3s's own helm-controller (a `HelmChart` resource, same mechanism k3s uses for Traefik), so `kubectl apply` is enough — no manual `helm install`. Bump `spec.version` to upgrade.
- The SQLite DB lives on a `local-path` PVC (`homarr-database`), so it survives pod restarts.
- `ingress.yml` + `traefik-loadbalancer.yml` follow the `xabits/` pattern: dedicated LAN-reachable Traefik entrypoint `kube-system/traefik-homarr` on `192.168.0.202`. The Cloudflare DNS record for `homarr.xafardero.us` must point there.

## Encryption key secret

The chart expects a `db-encryption` Secret holding the key Homarr uses to encrypt integration credentials in its DB. It is not committed (public repo); create it once per cluster before deploying, and keep a copy — losing it makes stored integration secrets unreadable:
```bash
kubectl apply -f homarr/namespace.yml
kubectl create secret generic db-encryption -n homarr \
  --from-literal=db-encryption-key="$(openssl rand -hex 32)"
```

Deploy:
```bash
kubectl apply -f homarr/
```
