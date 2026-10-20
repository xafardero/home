kubectl apply -f https://raw.githubusercontent.com/metallb/metallb/v0.15.3/config/manifests/metallb-native.yaml

Create an IPAddressPool (replace the range with free IPs in your LAN):

# metallb-pool.yaml
apiVersion: metallb.io/v1beta1
kind: IPAddressPool
metadata:
  name: default-address-pool
  namespace: metallb-system
spec:
  addresses:
  - 192.168.1.240-192.168.1.250
---
apiVersion: metallb.io/v1beta1
kind: L2Advertisement
metadata:
  name: default
  namespace: metallb-system

## Current pools (`ip-address-pool.yaml`)

- `default-address-pool` (`10.0.0.50-10.0.0.60`) — legacy, **not on the cluster's real LAN**. The node's actual subnet is `192.168.0.0/24`, so MetalLB's L2 ARP announcements for this range are never seen by real clients; anything allocated from it is unreachable. Left in place only because Traefik's primary service (`kube-system/traefik`, `10.0.0.50`) still references it.
- `lan-address-pool` (`192.168.0.200-192.168.0.210`) — the real, reachable range. Use this for any new `LoadBalancer` service.

The single `L2Advertisement` (`default`) has no pool selector, so it advertises both pools automatically — no extra config needed when adding a service from `lan-address-pool`.

If a newly-allocated IP doesn't get ARP-announced, check that the target Service actually has ready endpoints (`kubectl get endpoints <svc>`) — MetalLB's speaker won't announce an IP for a service with none, restarting the speaker pod (`kubectl delete pod -n metallb-system -l component=speaker`) can force a re-check once endpoints are healthy.
