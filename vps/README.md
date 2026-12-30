# VPS deployments

Doco-CD polls this public repository every three minutes and deploys the VPS Docker Compose projects from Git. No Git credential is needed. The Doco-CD controller is self-updating from the same repository.

## Stacks

| Stack | Compose file | Purpose |
| --- | --- | --- |
| Doco-CD | [doco-cd/compose.yaml](doco-cd/compose.yaml) | GitOps controller |
| Pangolin | [pangolin/docker-compose.yml](pangolin/docker-compose.yml) | Self-hosted control plane, Gerbil, and Traefik |
| Pangolin Site | [pangolin-site/docker-compose.yml](pangolin-site/docker-compose.yml) | Connect the VPS network to Pangolin |
| Pocket ID | [pocket-id/docker-compose.yml](pocket-id/docker-compose.yml) | Identity provider |
| Uptime Kuma | [uptime-kuma/docker-compose.yml](uptime-kuma/docker-compose.yml) | Service monitoring |

The root [.doco-cd.yml](../.doco-cd.yml) configures the projects and orders the application stacks after Pangolin. Application projects are currently paused in this configuration.

## Secrets

Doco-CD reads Bitwarden Secrets Manager at deploy time. Its machine-account access token is kept on the VPS at `/opt/doco-cd/secrets/bws_access_token`, outside Git. The deployment config contains Bitwarden secret UUID references for Pangolin, Pangolin Site, and Pocket ID; the UUIDs identify secrets but are not the secret values. Never commit secret values or the machine-account token.

The public repository needs no Git credential, but anyone who can merge deployment changes can run Compose workloads with Docker-host privileges. Protect writes to the deployment branch accordingly.

## Exposure

Only Pangolin's stack publishes ports. Pocket ID and Uptime Kuma are reachable only through Pangolin, over the shared `pangolin` Docker network, so do not add `ports` to application stacks.

The host firewall allows only TCP `80`, `443`, the SSH port, and UDP `51820`, `21820`, and it also covers ports published by Docker. See [Harden the host](../ansible/README.md#harden-the-host) to change it.

Only Doco-CD mounts the Docker socket, because it needs it to deploy. The socket gives root control of the VPS, so do not mount it in other stacks. In Uptime Kuma, monitor containers over HTTP by service name, for example `http://pocket-id:1411/healthz`.

## Persistent data

Application data will live under `/opt/homelab-data`, separate from the Doco-CD controller's state. The app directories are `pangolin/`, `pocket-id/`, and `uptime-kuma/`. Compose files use this absolute root so Doco-CD's Git checkout location cannot cause it to create empty replacement data directories.

For Pangolin requirements, first startup, licensing, and backups, see [pangolin/README.md](pangolin/README.md).
