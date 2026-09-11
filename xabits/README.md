# 🫓 xabits

Habit tracker (`xafardero/xabits`), served at `https://xabits.xafardero.us`.

`ingress.yml` routes through the shared Traefik ingress and gets its cert from cert-manager. Because Traefik's own primary IP sits on MetalLB's unreachable legacy pool (see `metallb/README.md`), `traefik-loadbalancer.yml` gives this ingress path its own dedicated, LAN-reachable `LoadBalancer` Service (`kube-system/traefik-xabits`, `192.168.0.200`) that selects the Traefik pods directly — the Cloudflare DNS record for `xabits.xafardero.us` points there.

Deploy:
```bash
kubectl apply -f xabits/namespace.yml && kubectl apply -f xabits/
```
