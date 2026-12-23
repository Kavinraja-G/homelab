# Homelab infrastructure

OpenTofu provisions the three-node Talos cluster, bootstraps Cilium and Flux, and configures the providers used by the cluster setup. The root module also writes Talos and Kubernetes client configuration files to `outputs/`; these files are created with restrictive permissions and are excluded from Git.

## Applying changes

Run OpenTofu from this directory. Provide the required sensitive variables, `bitwarden_access_token` and `flux_git_token`, through a local secret manager or environment variables; do not commit them.

```bash
tofu init
tofu plan
tofu apply
```

Review the plan before applying it, especially before changing Talos node addresses, disks, or network interfaces.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_bitwarden"></a> [bitwarden](#requirement\_bitwarden) | >= 0.16.0 |
| <a name="requirement_helm"></a> [helm](#requirement\_helm) | ~> 3.0 |
| <a name="requirement_kubernetes"></a> [kubernetes](#requirement\_kubernetes) | 3.4.0 |
| <a name="requirement_talos"></a> [talos](#requirement\_talos) | 0.11.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_bitwarden"></a> [bitwarden](#provider\_bitwarden) | 0.21.0 |
| <a name="provider_local"></a> [local](#provider\_local) | 2.9.1 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_flux_operator_bootstrap"></a> [flux\_operator\_bootstrap](#module\_flux\_operator\_bootstrap) | controlplaneio-fluxcd/flux-operator-bootstrap/kubernetes | 0.8.0 |
| <a name="module_talos"></a> [talos](#module\_talos) | ../modules/talos-baremetal | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [local_file.kube_config](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file) | resource |
| [local_file.machine_configs](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file) | resource |
| [local_file.talos_config](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_bitwarden_access_token"></a> [bitwarden\_access\_token](#input\_bitwarden\_access\_token) | Bitwarden Secrets Manager Machine account access token | `any` | n/a | yes |
| <a name="input_flux_git_token"></a> [flux\_git\_token](#input\_flux\_git\_token) | GitHub token used by Flux to read the repository over HTTPS | `string` | n/a | yes |
| <a name="input_kubernetes_version"></a> [kubernetes\_version](#input\_kubernetes\_version) | Kubernetes Version | `string` | `"v1.37.0"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_kube_config"></a> [kube\_config](#output\_kube\_config) | n/a |
| <a name="output_talos_config"></a> [talos\_config](#output\_talos\_config) | n/a |
<!-- END_TF_DOCS -->
