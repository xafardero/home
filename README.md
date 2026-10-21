# Home Lab Infrastructure

Declarative configuration for a Raspberry Pi home lab. Kubernetes services use raw manifests; hosts outside Kubernetes use Ansible. This public repository must never contain passwords, API tokens, real Kubernetes Secrets, or Terraform state.

## Start here

| Area | Purpose |
| --- | --- |
| [`ansible/`](ansible/README.md) | Configure Pi nodes, the standalone Pi-hole, cameras, and Frigate. |
| [`cert-manager/`](cert-manager/README.md) | Let's Encrypt issuers using Cloudflare DNS-01. |
| [`metallb/`](metallb/README.md) | LoadBalancer address pools. |
| [`traefik/`](traefik/README.md) | k3s-managed ingress controller notes. |
| [`monitoring/availability/`](monitoring/availability/README.md) | LAN availability probes and host-metric remote-write to Grafana Cloud. |
| [`grafana/host-metrics-dashboard/`](grafana/host-metrics-dashboard/README.md) | Versioned Grafana dashboard for LAN host metrics. |

Application and proxy directories have their own README: `frigate/`, `hola/`, `home/`, `nas/`, `pi-hole/`, `pihole-proxy/`, and `xabits/`.

## Deploy a Kubernetes service

1. Create required local secrets. Never apply example secret values to a real cluster.
2. Apply the namespace, then the application directory:

   ```bash
   kubectl apply -f <app-dir>/namespace.yml
   kubectl apply -f <app-dir>/
   ```

3. Check both workload and backend endpoints:

   ```bash
   kubectl get pods -n <namespace>
   kubectl get endpoints -n <namespace>
   ```

Use `letsencrypt-staging` before `letsencrypt-prod` for new certificates. A DNS-01 certificate can be Ready while the application still has no reachable endpoints.

## Network model

- k3s manages Traefik through its `HelmChart` resource. Do not install a separate Traefik Helm release.
- MetalLB's `default-address-pool` (`10.0.0.50-60`) is legacy and unreachable from the real LAN. New reachable LoadBalancer services must use `lan-address-pool` (`192.168.0.200-210`).
- Services needing reachable ingress use dedicated LoadBalancer Services selecting Traefik pods directly.
- Pi-hole manages private `*.home.xafardero.us` names and LAN-only `xafardero.us` through `ansible/pihole_local_dns.yml`.

## Run host automation

```bash
ansible-galaxy collection install -r ansible/requirements.yml
ansible-playbook -i ansible/inventory.ini ansible/<playbook>.yml
```

Copy an applicable `ansible/group_vars/<group>/vault.yml.example` to local `vault.yml` before running a playbook that needs credentials. `vault.yml` must remain ignored by Git.

## Validate changes

```bash
yamllint -f github .

find . -name '*.yml' -o -name '*.yaml' \
  | grep -v './monitoring/loki/' | grep -v './ansible/' \
  | grep -v './harbor/values.yml' | grep -v './.github/' | grep -v './.yamllint' \
  | xargs kubeconform -summary -output json -ignore-missing-schemas \
      -schema-location default \
      -schema-location 'https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json' \
      -strict
```

GitHub Actions also runs Gitleaks on YAML changes. Read [AGENTS.md](AGENTS.md) before changing infrastructure conventions.
