# Host metrics dashboard

Versioned Grafana dashboard for CPU, memory, root-disk free space, uptime, and
load across LAN devices. The **Host** selector filters all panels using the
stable `host` label added by
[`monitoring/availability/alloy-config-map.yml`](../../monitoring/availability/alloy-config-map.yml).

## Deploy

1. Create an ignored local variables file and enter a Grafana service-account
   token with dashboard provisioning permission:

   ```bash
   cd grafana/host-metrics-dashboard
   cp terraform.tfvars.example terraform.tfvars
   $EDITOR terraform.tfvars
   ```

2. Apply the dashboard:

   ```bash
   terraform init
   terraform apply
   ```

Metrics must be deployed first:

```bash
ansible-playbook -i ansible/inventory.ini ansible/pi_config.yml
kubectl apply -f monitoring/availability/
```
