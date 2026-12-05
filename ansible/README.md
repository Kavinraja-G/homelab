# Ansible VPS setup

Ansible bootstraps the VPS with Docker Engine, the Docker Compose plugin, Dockhand, and the Bitwarden Secrets Manager CLI required by Dockhand's Bitwarden provider. Application Compose stacks are managed from Git by Dockhand rather than copied or deployed by Ansible.

The inventory group is `vps`; its current host is `rengoku`. Add a new VPS to `inventory/hosts.ini` before bootstrapping it. SSH uses the local key at `~/.ssh/vps_hd`.

Run Ansible from this directory:

```bash
# Unlock the passphrase-protected key in the macOS SSH agent/Keychain
ssh-add --apple-use-keychain ~/.ssh/vps_hd

# Check connectivity
ansible vps -m ping

# Install Docker and Dockhand
ansible-playbook --ask-become-pass playbooks/setup.yml
```

Dockhand listens on the VPS loopback interface only. Open an SSH tunnel from your workstation:

```bash
ssh -N -i ~/.ssh/vps_hd -L 3000:127.0.0.1:3000 kavin@rengoku
```

Then visit `http://localhost:3000`. Complete Dockhand's first-run authentication setup before using it.

Dockhand's data and Git-managed stack files are stored under `/opt/dockhand/data`. Keep that directory backed up. The deployment uses a matching host/container path so Compose stacks can use relative bind mounts.

Connect Dockhand to this repository and deploy the required stack from `vps/`. To use Bitwarden Secrets Manager, add a Bitwarden provider in Dockhand's Secrets settings using a Machine Account access token. In the stack environment settings, set secret variables to `bws://<secret-UUID>` references; do not put Bitwarden credentials in Git. Deploy `pangolin-site` before stacks that use the external `pangolin` network. Its Compose file creates that shared network.

The Dockhand role pins the Bitwarden CLI version in `roles/dockhand/defaults/main.yml`, verifies the release archive checksum, and mounts the executable read-only at `/usr/local/bin/bws` inside Dockhand.
