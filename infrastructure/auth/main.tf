resource "pocketid_client" "app" {
  for_each = local.clients

  client_id     = each.key
  name          = each.value.name
  launch_url    = each.value.launch_url
  logo_url      = each.value.logo_url
  callback_urls = each.value.callback_urls
  is_public     = false
  pkce_enabled  = true

  allowed_user_groups = [pocketid_group.homelab_admin.id]
}

# Read by External Secrets in the cluster.
resource "bitwarden_secret" "client_secret" {
  for_each = local.clients

  key        = "${each.key}-oidc-client-secret"
  value      = pocketid_client.app[each.key].client_secret
  project_id = data.bitwarden_project.homelab.id
  note       = "Managed by OpenTofu (infrastructure/auth)"
}
