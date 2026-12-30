# VPS host bootstrap

Ansible prepares the VPS with Docker Engine and the Docker Compose plugin. Doco-CD deploys the application Compose stacks from Git and updates its own controller.

The inventory group is `vps`; its current host is `rengoku`. Add any new host to `inventory/hosts.ini` before running the playbook.

## Requirements

- Ansible installed on the workstation
- SSH access to the target host
- A local SSH key at `~/.ssh/vps_hd`
- Sudo access on the VPS

Run the following commands from this directory. The first command is for macOS and loads the key into the SSH agent:

```bash
ssh-add --apple-use-keychain ~/.ssh/vps_hd
ansible vps -m ping
ansible-playbook --ask-become-pass playbooks/setup.yml
```

## Harden the host

The `hardening` role restricts SSH to keys and the admin user, loads an nftables firewall, and reboots the host at 22:30 UTC (04:00 IST) when an update needs it.

Keep a second SSH session open and have the hosting provider's console ready, then preview and apply:

```bash
ansible-playbook --ask-become-pass playbooks/harden.yml --check --diff
ansible-playbook --ask-become-pass playbooks/harden.yml
```

The firewall filters traffic before Docker redirects it, so any port published by a Compose file stays closed until you add it to [nftables.conf.j2](roles/hardening/templates/nftables.conf.j2) and run the playbook again. The SSH port is read from the host and is not stored in this repository. If a new SSH connection fails after the rules load, the host removes them within two minutes.

To see what was dropped, run these on the VPS:

```bash
sudo nft list table inet vps
sudo journalctl -k --grep vps-drop
```

## Bootstrap Doco-CD

Confirm the Bitwarden secret UUID mappings in the root [.doco-cd.yml](../.doco-cd.yml) and push the changes to `main`. Then, from this directory, run the one-time self-updating bootstrap:

```bash
ansible-playbook --ask-become-pass playbooks/bootstrap-doco-cd.yml
```

Ansible securely prompts twice for a Bitwarden Secrets Manager machine-account access token, then stores it on the VPS at `/opt/doco-cd/secrets/bws_access_token` with mode `0600`. The token is not written to the repository or included in task output. Doco-CD polls the public repository, so no Git access token is required.

Doco-CD has no management UI and does not publish an HTTP port. Inspect it on the VPS with `docker ps` and `docker logs <doco-cd-container>`. For the deployed stacks and their persistent data locations, see [the VPS deployment guide](../vps/README.md).
