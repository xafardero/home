# Traefik

Traefik is the k3s built-in addon. k3s owns its `HelmChart`, install Job, Helm release, Service, and Deployment.

## Check the addon

```bash
kubectl get helmchart -n kube-system traefik
kubectl get pods -n kube-system -l app.kubernetes.io/name=traefik
kubectl get svc -n kube-system traefik
```

Do **not** run `helm install traefik traefik/traefik`. It creates a second release that conflicts with k3s-managed resources.

## Restore missing pods

If the HelmChart, Job, and Helm release look healthy but the Deployment or pods are missing, delete only the k3s install Job:

```bash
kubectl delete job -n kube-system helm-install-traefik
```

k3s recreates the Job and runs `helm upgrade` against the existing release.

## Reachable ingress addresses

The primary `kube-system/traefik` Service uses legacy MetalLB address `10.0.0.50`, which is unreachable from the real LAN. Apps requiring reachable HTTPS use a dedicated `LoadBalancer` Service that selects Traefik pods directly; see `kubernetes/apps/xabits/traefik-loadbalancer.yml`.
