# NAS HTTPS proxy

Traefik exposes the NAS portal at `https://nas.home.xafardero.us/portal/`. HTTP redirects to HTTPS. Do not use the NAS's direct `https://192.168.0.13:8001/portal/` address because it uses a self-signed certificate.

The proxy terminates the Let's Encrypt certificate and sends HTTPS to the external NAS endpoint at `192.168.0.13:8001`. Pi-hole maps the private name to reachable Traefik address `192.168.0.200`.

## Deploy and verify

```bash
kubectl apply -f kubernetes/apps/nas/
ansible-playbook -i ansible/inventory.ini ansible/pihole_local_dns.yml
kubectl get endpointslice -n nas nas-backend
kubectl get certificate -n nas nas-tls
```
