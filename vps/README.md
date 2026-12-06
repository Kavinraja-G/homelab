# VPS deployments

This directory contains Docker Compose stacks deployed from Git by Dockhand. Ansible prepares the VPS host with Docker and Dockhand; it does not deploy the application stacks.

## Stacks

| Stack | Compose file | Purpose |
| --- | --- | --- |
| Pangolin | [pangolin/docker-compose.yml](pangolin/docker-compose.yml) | Self-hosted control plane, Gerbil, and Traefik |
| Pangolin Site | [pangolin-site/docker-compose.yml](pangolin-site/docker-compose.yml) | Connect the VPS network to Pangolin |
| Pocket ID | [pocket-id/docker-compose.yml](pocket-id/docker-compose.yml) | Identity provider |
| Uptime Kuma | [uptime-kuma/docker-compose.yml](uptime-kuma/docker-compose.yml) | Service monitoring |

## Deployment order

The Pangolin core stack creates the shared Docker network named `pangolin`; Pocket ID and Uptime Kuma attach to it. Deploy Pangolin first, then deploy the Site connector and application stacks.

If replacing the previous Pangolin Cloud Site deployment, stop the old Site and application stacks before starting the self-hosted core. Both deployments use the `pangolin` network name and cannot own it at the same time.

See [pangolin/README.md](pangolin/README.md) for ports, first-start setup, licensing, backups, and authentication-page styling.

## Secrets and configuration

Set stack secrets and environment variables in Dockhand. Do not commit credentials to Git. The Pangolin core stack requires `PANGOLIN_SERVER_SECRET` and `LETSENCRYPT_EMAIL`; use Bitwarden-backed references for secret values.

The Pangolin configuration uses `imkavin.dev` as the resource domain and `pangolin.imkavin.dev` as the dashboard hostname.
