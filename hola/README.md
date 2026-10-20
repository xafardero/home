# 👋 hola

Test echo page (`hashicorp/http-echo`), served at `https://hola.xafardero.us`.

Same pattern as `xabits/`: `ingress.yml` routes through the shared Traefik ingress with a cert-manager cert, and `traefik-loadbalancer.yml` gives it its own LAN-reachable Traefik entrypoint (`kube-system/traefik-hola`, `192.168.0.201`). The Cloudflare DNS record for `hola.xafardero.us` must point there.

Deploy:
```bash
kubectl apply -f hola/namespace.yml && kubectl apply -f hola/
```
