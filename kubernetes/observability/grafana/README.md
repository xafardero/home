# Local Grafana

Grafana runs on `pi-worker-01` with its SQLite data on the worker's attached HDD. It queries the local Prometheus Service and is served through the dedicated Traefik LoadBalancer Service.

## Deploy

1. Create the ignored admin Secret:

   ```bash
   cp kubernetes/observability/grafana/grafana-secret.yml.example \
     kubernetes/observability/grafana/grafana-secret.yml
   $EDITOR kubernetes/observability/grafana/grafana-secret.yml
   ```

2. Apply the manifests:

   ```bash
   kubectl apply -f kubernetes/observability/grafana/
   ```

3. Retrieve the admin password when needed:

   ```bash
   kubectl get secret -n monitoring grafana-admin \
     -o jsonpath='{.data.GF_SECURITY_ADMIN_PASSWORD}' | base64 -d; echo
   ```

The hostname must resolve to the dedicated Traefik LoadBalancer address through Pi-hole local DNS.
