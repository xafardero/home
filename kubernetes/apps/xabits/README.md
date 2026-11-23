# xabits

Habit tracker (`xafardero/xabits`) at `https://xabits.xafardero.us`.

The Kubernetes `Ingress` requests its certificate through cert-manager. `traefik-loadbalancer.yml` creates `kube-system/traefik-xabits` at `192.168.0.200`, a reachable Traefik entrypoint that selects the Traefik pods directly.

## Deploy

```bash
kubectl apply -f kubernetes/apps/xabits/namespace.yml
kubectl apply -f kubernetes/apps/xabits/
kubectl get pods -n xabits
kubectl get endpoints -n xabits xabits-service
```

Point the Cloudflare DNS record for `xabits.xafardero.us` at `192.168.0.200`.
