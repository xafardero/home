# hola

A `hashicorp/http-echo` test service at `https://hola.xafardero.us`.

`ingress.yml` routes to the app through Traefik and requests a Let's Encrypt certificate through cert-manager. `traefik-loadbalancer.yml` creates `kube-system/traefik-hola` at `192.168.0.201`, because Traefik's primary MetalLB address is unreachable on the LAN.

## Deploy

```bash
kubectl apply -f kubernetes/apps/hola/namespace.yml
kubectl apply -f kubernetes/apps/hola/
kubectl get pods -n hola
kubectl get endpoints -n hola hola-service
```

Point the Cloudflare DNS record for `hola.xafardero.us` at `192.168.0.201`.
