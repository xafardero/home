# NAS HTTPS proxy

## Access

Use `https://nas.home.xafardero.us/portal/`.

Do not use the NAS's direct `https://192.168.0.13:8001/portal/` endpoint: it
uses a self-signed certificate and browsers will mark it insecure. HTTP on the
named endpoint redirects to HTTPS.

## Architecture

Traefik terminates the publicly trusted Let's Encrypt certificate for
`nas.home.xafardero.us` and proxies encrypted traffic to the NAS on the LAN.

Pi-hole resolves this private name to Traefik's reachable MetalLB address
(`192.168.0.200`). The record is managed by
`ansible/pihole_local_dns.yml`.

Apply the proxy manifests:

```bash
kubectl apply -f nas/
```

Apply the Pi-hole records:

```bash
ansible-playbook -i ansible/inventory.ini ansible/pihole_local_dns.yml
```
