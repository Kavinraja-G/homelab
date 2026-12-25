locals {
  grafana_url   = "https://${nonsensitive(data.bitwarden_secret.grafana_domain.value)}"
  dailyrill_url = trimsuffix(nonsensitive(data.bitwarden_secret.dailyrill_base_url.value), "/")

  # One entry per app. The key is the OIDC client ID.
  clients = {
    grafana = {
      name          = "Grafana"
      logo_url      = "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/svg/grafana.svg"
      launch_url    = local.grafana_url
      callback_urls = ["${local.grafana_url}/login/generic_oauth"]
    }
    dailyrill = {
      name          = "DailyRill"
      logo_url      = "https://cdn.jsdelivr.net/gh/Kavinraja-G/DailyRill@v0.1.0/web/static/icon.svg"
      launch_url    = local.dailyrill_url
      callback_urls = ["${local.dailyrill_url}/api/v1/auth/oidc/callback"]
    }
  }
}
