# Members are added in the Pocket ID UI.
resource "pocketid_group" "homelab_admin" {
  name          = "homelab-admin"
  friendly_name = "Homelab Admin"
}