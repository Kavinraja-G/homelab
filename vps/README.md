# VPS Deployments

Docker Compose workloads for VPS hosts are stored in this directory and deployed from Git by Dockhand. Ansible bootstraps the VPS with Docker and Dockhand.

Current deployments:

- Pangolin self-hosted core
- Pangolin VPS Site (newt)
- Pocket ID
- Uptime Kuma

Configure stack-specific secrets in Dockhand rather than committing them to this repository. The self-hosted Pangolin stack creates the shared `pangolin` network used by Pocket ID and Uptime Kuma. Stop the old Cloud Site and app stacks before deploying the core, then redeploy the app stacks.

Set `PANGOLIN_SERVER_SECRET` in Dockhand to a Bitwarden-backed secret reference and set `LETSENCRYPT_EMAIL` to your ACME contact email. The Pangolin config uses `imkavin.dev` as its resource base domain and `pangolin.imkavin.dev` as its dashboard hostname.
