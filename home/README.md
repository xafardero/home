# xafardero.us home page

A static directory for the home-lab services. It is served at
`https://xafardero.us` **on the home LAN only**.

The page links to Homarr, Xabits, Hola, Pi-hole, the NAS, Frigate, and the two
camera RTSP addresses.

## Deploy

1. Apply the Kubernetes resources:

   ```bash
   kubectl apply -f home/namespace.yml
   kubectl apply -f home/
   ```

2. Apply the Pi-hole DNS override:

   ```bash
   ansible-playbook -i ansible/inventory.ini ansible/pihole_local_dns.yml
   ```

3. Verify the certificate, pod, and local HTTPS route:

   ```bash
   kubectl get certificate -n home home-page-tls
   kubectl get pods -n home
   curl --resolve xafardero.us:443:192.168.0.203 https://xafardero.us
   ```

## DNS and access

Pi-hole resolves `xafardero.us` to the dedicated Traefik LoadBalancer at
`192.168.0.203`. This is the LAN-only access control: do not create or point a
public Cloudflare A/AAAA record at that address.

cert-manager still uses Cloudflare DNS-01 to issue the public trusted
certificate. DNS-01 does not require the site to be publicly reachable.

## Update the links

Edit `config-map.yml`, then apply the directory again:

```bash
kubectl apply -f home/
```
