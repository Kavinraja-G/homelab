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

## Bootstrap Doco-CD

Confirm the Bitwarden secret UUID mappings in the root [.doco-cd.yml](../.doco-cd.yml) and push the changes to `main`. Then, from this directory, run the one-time self-updating bootstrap:

```bash
ansible-playbook --ask-become-pass playbooks/bootstrap-doco-cd.yml
```

Ansible securely prompts twice for a Bitwarden Secrets Manager machine-account access token, then stores it on the VPS at `/opt/doco-cd/secrets/bws_access_token` with mode `0600`. The token is not written to the repository or included in task output. Doco-CD polls the public repository, so no Git access token is required.

Doco-CD has no management UI and does not publish an HTTP port. Inspect it on the VPS with `docker ps` and `docker logs <doco-cd-container>`. For the deployed stacks and their persistent data locations, see [the VPS deployment guide](../vps/README.md).
