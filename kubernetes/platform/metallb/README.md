# MetalLB

MetalLB provides `LoadBalancer` IPs for this cluster. Apply the installed resources in this directory:

```bash
kubectl apply -f kubernetes/platform/metallb/
```

## Address pools

| Pool | Range | Use |
| --- | --- | --- |
| `default-address-pool` | `10.0.0.50-10.0.0.60` | Legacy only. This range is not on the real LAN and is unreachable from clients. |
| `lan-address-pool` | `192.168.0.200-192.168.0.210` | Use for every new reachable `LoadBalancer` Service. |

The unscoped `L2Advertisement` advertises both pools. New services should request an address from `lan-address-pool`, either with a pool annotation or a fixed IP in that range.

## Verify an allocation

```bash
kubectl get svc -A
kubectl get endpoints -A
```

MetalLB does not advertise a service that has no ready endpoints. If endpoints are ready but an address is still not announced, restart its speakers:

```bash
kubectl delete pod -n metallb-system -l component=speaker
```
