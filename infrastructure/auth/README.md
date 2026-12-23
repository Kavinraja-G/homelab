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

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_bitwarden"></a> [bitwarden](#requirement\_bitwarden) | >= 0.16.0 |
| <a name="requirement_pocketid"></a> [pocketid](#requirement\_pocketid) | ~> 3.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_bitwarden"></a> [bitwarden](#provider\_bitwarden) | 0.24.0 |
| <a name="provider_pocketid"></a> [pocketid](#provider\_pocketid) | 3.1.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [bitwarden_secret.client_secret](https://registry.terraform.io/providers/maxlaverse/bitwarden/latest/docs/resources/secret) | resource |
| [pocketid_client.app](https://registry.terraform.io/providers/pocket-id/pocketid/latest/docs/resources/client) | resource |
| [pocketid_group.homelab_admin](https://registry.terraform.io/providers/pocket-id/pocketid/latest/docs/resources/group) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_bitwarden_access_token"></a> [bitwarden\_access\_token](#input\_bitwarden\_access\_token) | Bitwarden Secrets Manager Machine account access token | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->