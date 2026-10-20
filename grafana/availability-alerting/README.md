# Grafana Cloud availability alerting

This Terraform provisions the Grafana folder, alert rule, Telegram contact
point, and notification route for the metrics emitted by
[`monitoring/availability`](../../monitoring/availability).

## Secrets and state

- Copy `terraform.tfvars.example` to `terraform.tfvars` and fill it locally.
  The real file is ignored by Git.
- Do not commit Terraform state: it contains the Telegram token. Use an
  encrypted remote backend before sharing state or running this from CI.
- Use a Grafana service-account token, not a personal access token.

## Important: existing notification routes

`grafana_notification_policy` manages Grafana's **entire** notification-policy
tree. It is disabled by default. First import and merge the existing routes,
set `default_contact_point` to the existing root receiver, then set
`manage_notification_policy = true`. Do not enable it until the current policy
has been captured in this file.

## Run

```bash
cp terraform.tfvars.example terraform.tfvars
# Fill in local values.
terraform init
terraform plan
# Review the plan, including the notification policy, then:
terraform apply
```

The alert evaluates `probe_success{job="availability"}` every minute. It fires
after five minutes of failure and resolves automatically after recovery.
