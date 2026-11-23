# xafardero.us home page

A static LAN-only service directory at `https://xafardero.us`. It links to home-lab services and camera RTSP addresses.

## Deploy

1. Apply the Kubernetes resources:

   ```bash
   kubectl apply -f kubernetes/apps/home/namespace.yml
   kubectl apply -f kubernetes/apps/home/
   ```

2. Apply Pi-hole's private DNS record:

   ```bash
   ansible-playbook -i ansible/inventory.ini ansible/pihole_local_dns.yml
   ```

3. Verify the workload, certificate, and LAN route:

   ```bash
   kubectl get pods -n home
   kubectl get endpoints -n home home-page
   kubectl get certificate -n home home-page-tls
   curl --resolve xafardero.us:443:192.168.0.203 https://xafardero.us
   ```

## DNS and updates

Pi-hole resolves `xafardero.us` to the dedicated Traefik LoadBalancer at `192.168.0.203`. Do not create a public Cloudflare A or AAAA record for this LAN-only address. cert-manager can still issue its publicly trusted certificate through Cloudflare DNS-01.

Edit `config-map.yml` to change page links, then redeploy:

```bash
kubectl apply -f kubernetes/apps/home/
```
