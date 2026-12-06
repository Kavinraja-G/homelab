# Pangolin site connector

Flux deploys the Pangolin Newt Helm chart as the `homelab` site. The release uses chart version `1.5.0` and enables client connections with `acceptClients: true`.

## Credentials

The [ExternalSecret](credentials.yaml) creates the `newt-cred` Kubernetes Secret from Bitwarden Secrets Manager. Create these three Bitwarden secrets with the corresponding values:

| Secret name | Value |
| --- | --- |
| `homelab-newt-id` | Newt site ID from Pangolin |
| `homelab-newt-secret` | Newt site secret from Pangolin |
| `homelab-pangolin-endpoint` | Pangolin server endpoint, such as `https://pangolin.example.com` |

The ExternalSecret refreshes every hour. Do not commit Newt credentials to Git.

## Verification

Flux manages the release and the `newt-cred` Secret. Check their status without displaying secret values:

```bash
kubectl get helmrelease newt -n pangolin
kubectl get externalsecret newt-cred -n pangolin
kubectl get secret newt-cred -n pangolin
```

The chart configuration is in [helmrelease.yaml](helmrelease.yaml); the Bitwarden mappings are in [credentials.yaml](credentials.yaml).
