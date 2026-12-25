data "bitwarden_project" "homelab" {
  id = "2fe2c5ed-e055-44a6-89a6-b3bb00fb55b1"
}

data "bitwarden_secret" "pocket_id_url" {
  id = "93718e0b-4f9c-4899-8a9a-b3ce0076158f"
}

data "bitwarden_secret" "grafana_domain" {
  id = "37d80bcf-8508-4f59-a044-b3ce013c88a7"
}

data "bitwarden_secret" "dailyrill_base_url" {
  id = "b4a2304a-48ea-4d9f-ba6a-b52b011c435f"
}