terraform {
  required_providers {
    pocketid = {
      source  = "pocket-id/pocketid"
      version = "~> 3.0"
    }
    bitwarden = {
      source  = "maxlaverse/bitwarden"
      version = ">= 0.16.0"
    }
  }
}

provider "bitwarden" {
  access_token          = var.bitwarden_access_token
  client_implementation = "embedded"
}

# API token comes from POCKETID_API_TOKEN.
provider "pocketid" {
  base_url = data.bitwarden_secret.pocket_id_url.value
}
