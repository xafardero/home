# Availability monitoring

This directory probes the LAN from Kubernetes every minute and remote-writes
`probe_*` metrics to Grafana Cloud. The Terraform in
[`../../grafana/availability-alerting`](../../grafana/availability-alerting)
creates the Telegram contact point, alert rules, and notification policy.

## Targets

| Name | Target | Check |
| --- | --- | --- |
| Pi-hole | `192.168.0.15:8880/admin/` | HTTP |
| Frigate | `192.168.0.35:8971/` | HTTP |
| cam1 | `192.168.0.38:554` | RTSP TCP port |
| cam2 | `192.168.0.37:8554` | RTSP TCP port |

## Deploy

1. Create the untracked secret from the example. Use a Grafana Cloud Metrics
   Publisher token; do not reuse a Grafana UI/API token.

   ```bash
   cp monitoring/availability/grafana-cloud-secret.yml.example \
     monitoring/availability/grafana-cloud-secret.yml
   ```

2. Fill in the secret, then apply the code:

   ```bash
   kubectl apply -f monitoring/namespace.yaml
   kubectl apply -f monitoring/availability/
   ```

3. Configure the Grafana resources with Terraform:

   ```bash
   cd grafana/availability-alerting
   cp terraform.tfvars.example terraform.tfvars
   # Fill in terraform.tfvars from local secrets, then:
   terraform init
   terraform plan
   terraform apply
   ```

4. Test one target at a time. An alert fires after five failed minutes and a
   resolved Telegram message is sent when the target returns.

The secret files are deliberately ignored by Git.
