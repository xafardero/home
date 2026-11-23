# Frigate HTTPS proxy

Frigate runs in Kubernetes with live view and detection enabled; recording and snapshots are disabled. Traefik exposes its UI at `https://frigate.home.xafardero.us` and terminates the Let's Encrypt certificate before forwarding HTTPS to Frigate's authenticated port `8971`.

Pi-hole maps the private name to the dedicated Traefik LoadBalancer IP `192.168.0.202`. Do not use Frigate's pod IP or its self-signed HTTPS endpoint directly.

## Deploy

```bash
kubectl apply -f kubernetes/apps/frigate/
ansible-playbook -i ansible/inventory.ini ansible/pihole_local_dns.yml
kubectl get deployment,pod,pvc -n frigate
kubectl get certificate -n frigate frigate-tls
```

The first startup creates the Frigate `admin` user and logs its generated password. Retrieve it with:

```bash
kubectl logs -n frigate deployment/frigate | grep -A4 "Created a default user"
```
