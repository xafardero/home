# Frigate HTTPS proxy

## Access

Use `https://frigate.home.xafardero.us`.

Do not use Frigate's direct `https://192.168.0.35:8971` endpoint: it uses a
self-signed certificate and browsers will mark it insecure. HTTP on the named
endpoint redirects to HTTPS.

## Architecture

Traefik terminates the publicly trusted Let's Encrypt certificate for
`frigate.home.xafardero.us` and proxies encrypted traffic to Frigate on the LAN.

Pi-hole resolves this private name to Traefik's reachable MetalLB address
(`192.168.0.200`). The record is managed by
`ansible/pihole_local_dns.yml`.

Apply the proxy manifests:

```bash
kubectl apply -f frigate/
```

Apply the Pi-hole records:

```bash
ansible-playbook -i ansible/inventory.ini ansible/pihole_local_dns.yml
```
