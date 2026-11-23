# kube-state-metrics

Raw manifests for kube-state-metrics in `kube-system`. The deployment uses one replica of `k8s.gcr.io/kube-state-metrics/kube-state-metrics:v2.3.0`, a ServiceAccount, cluster-wide RBAC, and a metrics Service.

## Deploy

```bash
kubectl apply -f kubernetes/observability/kube-state-metrics/
kubectl rollout status deployment/kube-state-metrics -n kube-system
kubectl get svc -n kube-system kube-state-metrics
```

The exporter exposes application metrics on port `8080` and self-metrics on port `8081`.
