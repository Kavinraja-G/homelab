# Ansible VPS setup

Ansible bootstraps the VPS with Docker Engine, the Docker Compose plugin, and Dockhand. Application Compose stacks are managed from Git by Dockhand rather than copied or deployed by Ansible.

The inventory group is `vps`; its current host is `rengoku`. SSH uses the local key at `~/.ssh/vps_hd`.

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
