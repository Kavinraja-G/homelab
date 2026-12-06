# VPS host bootstrap

Ansible prepares VPS hosts with Docker Engine, the Docker Compose plugin, Dockhand, and the Bitwarden Secrets Manager CLI used by Dockhand's Bitwarden provider. Application stacks are deployed from Git by Dockhand, not by Ansible.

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

## Dockhand access

Dockhand listens on the VPS loopback interface. Open an SSH tunnel from the workstation:

```bash
ssh -N -i ~/.ssh/vps_hd -L 3000:127.0.0.1:3000 kavin@rengoku
```

Then open `http://localhost:3000` and complete Dockhand's first-run authentication setup.

## Deploying stacks

Connect Dockhand to this repository and deploy the required stack from [vps/](../vps/). Dockhand stores its data and Git-managed stack files under `/opt/dockhand/data`; back up that directory. The deployment uses matching host and container paths so Compose files can use relative bind mounts.

To use Bitwarden Secrets Manager, configure a Bitwarden provider in Dockhand's Secrets settings with a Machine Account access token. Set stack environment values to `bws://<secret-UUID>` references; do not commit Bitwarden credentials to Git. Deploy the self-hosted Pangolin core before applications that use its external Docker network.

The Dockhand role pins the Bitwarden CLI version in `roles/dockhand/defaults/main.yml`, verifies the release archive checksum, and mounts the executable read-only at `/usr/local/bin/bws` inside Dockhand.
