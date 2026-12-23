locals {
  grafana_url = "https://${nonsensitive(data.bitwarden_secret.grafana_domain.value)}"

  # One entry per app. The key is the OIDC client ID.
  clients = {
    grafana = {
      name          = "Grafana"
      logo_url      = "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/svg/grafana.svg"
      launch_url    = local.grafana_url
      callback_urls = ["${local.grafana_url}/login/generic_oauth"]
    }
  }
}
