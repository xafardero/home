# Home Lab Infrastructure

Declarative configuration for a Raspberry Pi–based home lab. The repository
keeps Kubernetes resources and Ansible host configuration in Git so services
can be reviewed and reproduced with `kubectl apply` and `ansible-playbook`.

> **Security:** this is a public repository. Never commit passwords, API tokens,
> generated Terraform state, or Kubernetes Secrets containing real values.

## Folders and current status

Status below was checked from the current Kubernetes context and LAN HTTPS
endpoints. **Working** means the checked endpoint returned HTTP 200; it is not
a substitute for monitoring or an application-level health check.

| Folder | What it contains | Current status |
| --- | --- | --- |
| [`ansible/`](ansible/README.md) | Host automation for Pi nodes, the standalone Pi-hole, cameras, and Frigate | Not a Kubernetes deployment; run manually with Ansible |
| [`cert-manager/`](cert-manager/README.md) | Let's Encrypt/Cloudflare DNS-01 issuers | Working: cert-manager controllers are running; managed certificates are ready |
| [`frigate/`](frigate/README.md) | HTTPS proxy to the LAN Frigate server | Proxy and certificate are deployed, but the HTTPS check returns **502**; the Frigate backend needs attention |
| [`grafana/`](grafana/availability-alerting/README.md) | Terraform for Grafana Cloud alerting and Telegram notifications | Configuration only; Terraform application state is local and not tracked here |
| [`hola/`](hola/README.md) | Small public HTTPS echo service | Working: pod is running and HTTPS returns 200 |
| [`homarr/`](homarr/README.md) | Homelab dashboard installed through k3s `HelmChart` | Working: pod is running and HTTPS returns 200 |
| [`home/`](home/README.md) | LAN-only service directory at `xafardero.us` | Ready to deploy: applies a Pi-hole DNS override and a dedicated Traefik address |
| [`mealie/`](mealie/README.md) | Recipe manager manifests and local storage definitions | Not deployed in the current cluster |
| [`metallb/`](metallb/README.md) | LoadBalancer address pools | Working: controller and speaker are running; use the LAN pool for new services |
| [`monitoring/`](monitoring/availability/README.md) | Availability probes and kube-state-metrics configuration | Availability Alloy and Blackbox Exporter pods are running; Grafana delivery is configured separately |
| [`nas/`](nas/README.md) | HTTPS proxy to the LAN NAS | Working: certificate and backend endpoint are ready; HTTPS returns 200 |
| [`pi-hole/`](pi-hole/README.md) | Legacy in-cluster Pi-hole manifests | Not deployed in the current cluster; Pi-hole runs separately on the LAN |
| [`pihole-proxy/`](pihole-proxy/README.md) | HTTPS proxy for the standalone Pi-hole admin UI | Working: certificate and backend endpoint are ready; HTTPS returns 200 |
| [`traefik/`](traefik/README.md) | Notes for the k3s-managed ingress controller | Working: the k3s Traefik pod is running |
| [`xabits/`](xabits/README.md) | Habit tracker application | Working: pod is running and HTTPS returns 200 |
| [`.github/`](.github/workflows/validate.yml) | CI for YAML linting, schema validation, and secret scanning | Runs on YAML changes pushed or proposed to GitHub |

## Architecture

- **Kubernetes:** a k3s-style cluster runs raw manifests; there is no
  Helm/Kustomize release state in this repository. The one exception is
  upstream charts represented declaratively by k3s `HelmChart` resources.
- **Ingress and TLS:** k3s-managed Traefik handles ingress. cert-manager obtains
  Let's Encrypt certificates with Cloudflare DNS-01 challenges.
- **Load balancers:** MetalLB assigns LAN addresses. Use `lan-address-pool`
  (`192.168.0.200-210`) for new services; its legacy `10.0.0.50-60` pool is not
  reachable from the real LAN.
- **Private names:** Pi-hole serves `*.home.xafardero.us` records. The
  `ansible/pihole_local_dns.yml` playbook manages them.
- **Persistent data:** stateful applications use local persistent volumes on
  the Pi hosts. Read an application's documentation before replacing or
  deleting a volume.

## Deploy a service

1. Install the cluster foundations before applications: MetalLB, cert-manager,
   and the k3s-managed Traefik addon. Follow the component READMEs above.
2. Create any documented secret locally. Secrets are intentionally excluded from
   Git; do not apply example values to a real cluster.
3. Apply one application directory:

   ```bash
   kubectl apply -f <app-dir>/namespace.yml
   kubectl apply -f <app-dir>/
   ```

4. Confirm the workload and its backing endpoints are ready:

   ```bash
   kubectl get pods -n <namespace>
   kubectl get endpoints -n <namespace>
   ```

For services exposed through a dedicated Traefik `LoadBalancer`, also verify
that its IP comes from `lan-address-pool` and that the required Cloudflare DNS
record points at that address.

## Run host automation

Ansible configures machines outside Kubernetes, including the standalone
Pi-hole host and camera hosts.

```bash
# Some playbooks require this collection first.
ansible-galaxy collection install -r ansible/requirements.yml

# Run one playbook against the repository inventory.
ansible-playbook -i ansible/inventory.ini ansible/<playbook>.yml
```

Copy the applicable `ansible/group_vars/<group>/vault.yml.example` to
`vault.yml` before a playbook needs credentials. The real vault file must stay
local and ignored by Git.

## Validate changes

Run these checks before committing manifest changes:

```bash
# YAML style
yamllint -f github .

# Kubernetes schemas (install kubeconform first)
find . -name '*.yml' -o -name '*.yaml' \
  | grep -v './monitoring/loki/' | grep -v './ansible/' \
  | grep -v './harbor/values.yml' | grep -v './.github/' | grep -v './.yamllint' \
  | xargs kubeconform -summary -output json -ignore-missing-schemas \
      -schema-location default \
      -schema-location 'https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json' \
      -strict
```

GitHub Actions runs the same YAML and schema checks, plus Gitleaks secret
scanning, on YAML changes.

## How services are exposed

- Public application names use `*.xafardero.us`, Cloudflare DNS, Traefik, and
  cert-manager. The root `xafardero.us` home page is intentionally LAN-only
  and resolved by Pi-hole.
- Private LAN names use `*.home.xafardero.us`. Pi-hole resolves them to the
  reachable Traefik address; `ansible/pihole_local_dns.yml` manages those
  records.
- The primary Traefik service still has the unreachable legacy address
  `10.0.0.50`. Public apps needing LAN reachability have dedicated Traefik
  `LoadBalancer` services on `192.168.0.200-210`.

## Contribution rules

- Keep application manifests flat and retain the directory's existing `.yml` or
  `.yaml` convention.
- Give every application an explicit namespace.
- Use `letsencrypt-staging` to test new certificate issuance before switching
  to `letsencrypt-prod`.
- Do not run a separate `helm install` for Traefik; k3s owns that release.
- Read [AGENTS.md](AGENTS.md) before changing infrastructure conventions.
