# Homelab auth

OpenTofu manages the `homelab-admin` group and the Pocket ID OIDC clients, and copies each client secret to Bitwarden Secrets Manager as `<app>-oidc-client-secret`. It has its own state, separate from [cluster](../cluster/). Only members of `homelab-admin` can sign in to these clients. Users and group membership are managed in the Pocket ID UI.

## Applying changes

Set these variables through a local secret manager or your shell; do not commit them.

- `TF_VAR_bitwarden_access_token`: machine account with write access to the homelab project.
- `POCKETID_API_TOKEN`: Pocket ID admin API key with `clients:read`, `clients:write`, `groups:read` and `groups:write`.

```bash
tofu init
tofu plan
tofu apply
```

The local state holds the client secrets in plain text. A client secret is only readable when the client is created, so importing an existing client does not recover it.

## Adding an app

Add an entry to `local.clients` in [locals.tf](locals.tf), apply, then reference `<app>-oidc-client-secret` from the app's `ExternalSecret`.
