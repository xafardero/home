# Pi-hole HTTPS proxy

Traefik exposes the standalone Pi-hole admin UI at `https://pi.home.xafardero.us/admin/login`. HTTP redirects to HTTPS. Do not use the direct `http://192.168.0.15:8880/admin/login` endpoint.

The proxy terminates the Let's Encrypt certificate and sends HTTP to the Pi-hole endpoint at `192.168.0.15:8880`. Pi-hole maps the private name to reachable Traefik address `192.168.0.200`.

## Deploy and verify

```bash
kubectl apply -f kubernetes/apps/pihole-proxy/
ansible-playbook -i ansible/inventory.ini ansible/pihole_local_dns.yml
kubectl get endpointslice -n pihole-proxy pihole-backend
kubectl get certificate -n pihole-proxy pihole-tls
```
