# Grafana Cloud availability alerting

Terraform for the Grafana folder, alert rule, Telegram contact point, and optional notification-policy tree used by [`monitoring/availability`](../../monitoring/availability/README.md).

The alert evaluates `probe_success{job="availability"}` every minute. It fires after five minutes of failure and resolves after recovery.

## Prepare local secrets and state

```bash
cd grafana/availability-alerting
cp terraform.tfvars.example terraform.tfvars
$EDITOR terraform.tfvars
```

`terraform.tfvars` and Terraform state contain secrets and must remain untracked. Use a Grafana service-account token, not a personal token. Use an encrypted remote backend before sharing state or running this from CI.

## Plan and apply

```bash
terraform init
terraform plan
terraform apply
```

`grafana_notification_policy` controls Grafana's entire notification-policy tree and is disabled by default. Before setting `manage_notification_policy = true`, import and merge the existing policy and configure `default_contact_point` to its current root receiver.
