# External Secrets bootstrap

Use this procedure to create or rotate the Bitwarden Secrets Manager access token used by the cluster's `ClusterSecretStore`. It reads the token interactively and writes only the SealedSecret manifest to disk.

Prerequisites: `kubectl` configured for the cluster and `kubeseal` installed. The Sealed Secrets controller runs in the `kubeseal` namespace as `kubeseal-sealed-secrets`.

From the repository root, enter the token at the prompt and pipe a temporary Kubernetes Secret directly to `kubeseal`:

```bash
printf 'BWS access token: '
read -s BWS_ACCESS_TOKEN
printf '\n'

kubectl create secret generic bws-access-token \
  --namespace external-secrets \
  --from-literal=ACCESS_TOKEN="$BWS_ACCESS_TOKEN" \
  --dry-run=client \
  --output yaml |
kubeseal \
  --format yaml \
  --controller-name kubeseal-sealed-secrets \
  --controller-namespace kubeseal \
  > kubernetes/system/external-secrets/secret.yaml

unset BWS_ACCESS_TOKEN
```

Review the generated SealedSecret and validate it before committing:

```bash
kubectl apply \
  --dry-run=client \
  --validate=true \
  -f kubernetes/system/external-secrets/secret.yaml
```

Never save or commit the plaintext access token or an unsealed Secret manifest.
