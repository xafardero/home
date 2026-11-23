# cert-manager

cert-manager issues TLS certificates with Let's Encrypt and Cloudflare DNS-01. This directory defines the `letsencrypt-staging` and `letsencrypt-prod` `ClusterIssuer` resources.

## Install

1. Install cert-manager and create its namespace if the upstream manifest has not already done so:

   ```bash
   kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.20.0/cert-manager.yaml
   kubectl apply -f kubernetes/platform/cert-manager/namespace.yaml
   ```

2. Create the Cloudflare token locally. It must have DNS edit access for the relevant zone and must not be committed.

   ```bash
   kubectl create secret generic cloudflare-api-token \
     --namespace cert-manager \
     --from-literal=api-token='<CLOUDFLARE_API_TOKEN>'
   ```

3. Apply and verify the issuers:

   ```bash
   kubectl apply -f kubernetes/platform/cert-manager/issuer.yml
   kubectl get clusterissuer
   ```

## Use an issuer

Use `letsencrypt-staging` first. Its certificates are untrusted but avoid production rate limits. After DNS-01 issuance succeeds, switch the resource to `letsencrypt-prod`.

DNS-01 validates DNS ownership only. Also check the backing service endpoints before treating a Ready certificate as proof that an app is reachable.
