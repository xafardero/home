# Frigate HTTPS proxy

Traefik exposes the Frigate UI at `https://frigate.home.xafardero.us`. HTTP redirects to HTTPS. Do not use Frigate's direct `https://192.168.0.35:8971` address because it uses a self-signed certificate.

The proxy terminates the Let's Encrypt certificate and sends HTTPS to the external Frigate endpoint at `192.168.0.35:8971`. Pi-hole maps the private name to reachable Traefik address `192.168.0.200`.

## Deploy

```bash
kubectl apply -f frigate/
ansible-playbook -i ansible/inventory.ini ansible/pihole_local_dns.yml
kubectl get endpointslice -n frigate frigate-backend
kubectl get certificate -n frigate frigate-tls
```

The Frigate Docker host itself is configured by `ansible/frigate.yml`; install the required collection first:

```bash
ansible-galaxy collection install -r ansible/requirements.yml
ansible-playbook -i ansible/inventory.ini ansible/frigate.yml
```
