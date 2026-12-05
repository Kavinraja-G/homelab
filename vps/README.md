# VPS Deployments

Docker Compose workloads for VPS hosts are stored in this directory and deployed from Git by Dockhand. Ansible bootstraps the VPS with Docker and Dockhand.

Current deployments:

- Pangolin Site
- Glance Agent
- Pocket ID
- Uptime Kuma

Configure stack-specific secrets in Dockhand rather than committing them to this repository. The Pangolin Site stack creates the `pangolin` Docker network; other stacks that use it declare the network as external.
