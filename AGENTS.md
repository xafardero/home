# AGENTS.md

This file provides guidance to coding agents working in this repository.

## Repository purpose

This is a personal home-lab infrastructure repo, not an application codebase. It holds two kinds of declarative config:

- **Kubernetes manifests** (raw YAML, no Helm/Kustomize) for apps and cluster components running on a home k3s-style cluster. Upstream charts, when needed, are consumed only via k3s's `HelmChart` custom resource, never a hand-run `helm install`, so everything still deploys with `kubectl apply`.
- **Ansible playbooks** (`ansible/`) for configuring hosts that live *outside* the cluster (Raspberry Pi nodes, a standalone Pi-hole box, camera boards).

There is no build step, package manager, or test suite — "correctness" means valid YAML that matches Kubernetes schemas, and playbooks that target the right inventory group.

## Validation commands

CI (`.github/workflows/validate.yml`) runs these on every push/PR touching `*.yml`/`*.yaml`; run them locally before committing:

```bash
# Lint YAML style (uses .yamllint config at repo root)
yamllint -f github .

# Validate Kubernetes manifests against schemas (excludes ansible/, monitoring/loki/, .github/)
find . -name '*.yml' -o -name '*.yaml' \
  | grep -v './monitoring/loki/' | grep -v './ansible/' \
  | grep -v './harbor/values.yml' | grep -v './.github/' | grep -v './.yamllint' \
  | xargs kubeconform -summary -output json -ignore-missing-schemas \
      -schema-location default \
      -schema-location 'https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json' \
      -strict
```

Secret scanning (gitleaks) also runs in CI — never commit real credentials (see Secrets section below).

Apply a single app for testing against the live cluster:
```bash
kubectl apply -f <app-dir>/namespace.yml && kubectl apply -f <app-dir>/
```

## Kubernetes manifest structure

Each top-level app directory (`pi-hole/`, `xabits/`, `monitoring/kube-state-metrics-configs/`, etc.) is a flat set of raw manifests, no per-app subfolders. When present, files follow this order/sequence:

`namespace.yml` → `storage-class.yml` → `persistent-volume.yml` → `persistent-volume-claim.yml` → `deployment.yml` → `service.yml` → `ingress.yml`

Conventions to preserve:
- **Namespaces are explicit** — every app has its own `namespace.yml`; check it before assuming a namespace name.
- **Ingress pattern**: `ingressClassName: traefik`, host `<app>.xafardero.us` on the live Cloudflare-managed domain, plus `cert-manager.io/*` annotations (`acme-challenge-type: dns01`, `cluster-issuer: letsencrypt-prod` or `letsencrypt-staging`, `dns01-provider: cloudflare`) and a matching `tls` block. See `xabits/ingress.yml` as the canonical example.
- **cert-manager** (`cert-manager/`) provides two `ClusterIssuer`s — use `letsencrypt-staging` to validate DNS/ACME before switching an ingress to `letsencrypt-prod`. Note that DNS-01 issuance succeeds independently of whether Traefik or the app is actually reachable, so a `Ready` certificate is not proof the app is serving traffic — check `kubectl get endpoints` for the ingress's backing service too.
- **MetalLB** (`metallb/`) hands out external IPs to `LoadBalancer` services. There are two `IPAddressPool`s: `default-address-pool` (`10.0.0.50-60`) is legacy and **not on the real LAN** (the cluster's actual subnet is `192.168.0.0/24`), so IPs from it are unreachable from any real client — don't allocate new services from it. `lan-address-pool` (`192.168.0.200-210`) is the real, reachable range; use it for anything new. A shared ingress host (Traefik's primary `10.0.0.50`) is also stuck on the dead pool — apps that need a real reachable HTTPS entrypoint get their own dedicated `LoadBalancer` Service selecting the Traefik pods with an IP from `lan-address-pool` (see `xabits/traefik-loadbalancer.yml`), rather than sharing Traefik's broken default IP.
- **Traefik** is k3s's built-in ingress controller, installed via k3s's own `HelmChart` custom resource (`kubectl get helmchart -n kube-system traefik`), not a manually-run `helm install`. If Traefik's Deployment/pods go missing while the `HelmChart`/Job/Helm release still show healthy, don't reinstall via a separate `helm install` (creates a conflicting release) — delete the `kube-system/helm-install-traefik` Job instead; k3s recreates it and re-runs `helm upgrade` against the existing release.
- **File extension**: the repo mixes `.yml` and `.yaml` — match whatever extension the target directory already uses.
- **Persistent data**: don't convert `persistent-volume*.yml`/`persistent-volume-claim.yml` to ephemeral volumes without confirming data migration first — some apps, including Pi-hole, store real data on the Pi's local disk (`/var/...`, created manually per that app's README).
- Cluster-wide components (Traefik, MetalLB, cert-manager) affect the whole cluster — treat changes there as higher-risk than a single app's manifests.

## Ansible structure (`ansible/`)

Playbooks target hosts *outside* Kubernetes, defined in `ansible/inventory.ini` groups: `raspberry_pis`, `pihole_hosts`, and `camera_capture_hosts`. Per-group variables live in `ansible/group_vars/<group>/vars.yml`.

- `pi_config.yml` — installs `node_exporter` on `raspberry_pis`, scraped by in-cluster Prometheus.
- `grafana_cloud_metrics.yml` — ships host + Pi-hole metrics from `pihole_hosts` to Grafana Cloud.
- `camera_capture.yml` — on `camera_capture_hosts` (Pi Zero + Pi Camera), replaces motionEye with hardware `rpicam-vid` → `ffmpeg` remux → mediamtx RTSP (no software transcoding; a Pi Zero core can't do it in real time).
- Frigate runs in Kubernetes from the raw manifests in `frigate/` (live view only; recording disabled). It uses a `local-path` PVC for its configuration/database and is currently pinned to `main-pi` because cross-node pod networking to `pi-worker-01` needs remediation before it can safely serve ingress traffic.

Run a playbook:
```bash
ansible-playbook -i ansible/inventory.ini ansible/<playbook>.yml
```

### Secrets

This repo is public — real credentials never get committed. Group vars needing secrets live in `group_vars/<group>/vault.yml` (gitignored, machine-local only); each such group ships a `vault.yml.example` template:
```bash
cp ansible/group_vars/pihole_hosts/vault.yml.example ansible/group_vars/pihole_hosts/vault.yml
```
If `vault.yml` ever shows up in `git status` as anything other than ignored, stop and check `.gitignore` before committing.

### Public-repository commit gate

Assume **everything in this repository will be public**. Before every commit, inspect the staged diff for credentials and home-security-sensitive data. Do not commit API keys, passwords, tokens, private keys, certificates, Cloudflare credentials, internal access details, camera feeds, precise home/network topology beyond what is intentionally public, or any data that could compromise the home or its occupants. Remove or replace sensitive values with documented placeholders, ensure local secret files are gitignored, and run the repository's secret scan before committing.
