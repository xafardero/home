# Pi-hole HTTPS proxy

## Access

Use `https://pi.home.xafardero.us/admin/login`.

Do not use the direct `http://192.168.0.15:8880/admin/login` endpoint. Traefik
redirects HTTP to HTTPS and terminates a publicly trusted Let's Encrypt
certificate.

## Architecture

Pi-hole serves HTTP on the LAN. Traefik proxies it behind HTTPS at
`pi.home.xafardero.us`.

Pi-hole resolves this private name to Traefik's reachable MetalLB address
(`192.168.0.200`). The record is managed by
`ansible/pihole_local_dns.yml`.

Apply the proxy manifests:

```bash
kubectl apply -f pihole-proxy/
```

Apply the Pi-hole records:

```bash
ansible-playbook -i ansible/inventory.ini ansible/pihole_local_dns.yml
```
