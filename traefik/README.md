🔧 Step 5: Deploy Traefik ingress

This cluster actually runs Traefik as **k3s's built-in addon**, not a manually-run Helm install. k3s installs it itself via a `HelmChart` custom resource (`kubectl get helmchart -n kube-system traefik`), owned by a `k3s.cattle.io/v1 Addon`, applied through k3s's own helm-controller. Don't `helm install traefik traefik/traefik` by hand — it creates a second, unmanaged release that conflicts with k3s's on the same `Service`/`Deployment` names.

Check it's running:

kubectl get pods -n kube-system -l app.kubernetes.io/name=traefik
kubectl get svc -n kube-system traefik

## If Traefik's pods disappear

The `HelmChart`/install `Job`/Helm release can all report healthy even after someone deletes the actual `Deployment` out-of-band (this happened once — see repo history). To repair, force k3s to re-run the existing install rather than creating a new release:

kubectl delete job -n kube-system helm-install-traefik

The Job is owned by the `traefik` `HelmChart` resource, so k3s recreates it immediately and re-runs `helm upgrade` against the existing `traefik` release — idempotent, no conflicting release.

## MetalLB IP

Traefik's primary `Service` (`kube-system/traefik`) gets its external IP from MetalLB's `default-address-pool`, which is a legacy, LAN-unreachable range (see `metallb/README.md`). Apps that need a working HTTPS entrypoint should not rely on that IP — see `xabits/traefik-loadbalancer.yml` for the pattern of giving an app its own dedicated, reachable `LoadBalancer` Service that selects the Traefik pods directly.
