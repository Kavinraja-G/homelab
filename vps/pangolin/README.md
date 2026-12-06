# Self-hosted Pangolin

This Dockhand stack runs Pangolin Enterprise, Gerbil, and Traefik. Pangolin and the application stacks share the Docker network named `pangolin`. The Pangolin Site connector is deployed separately from [vps/pangolin-site](../pangolin-site/).

## Requirements

- Point `pangolin.imkavin.dev` to the VPS public IP.
- Allow TCP `80` and `443` and UDP `51820` and `21820` through both the host and provider firewalls. UDP `51820` is used for site tunnels; UDP `21820` is used for client relays.
- Set `PANGOLIN_SERVER_SECRET` in Dockhand to a secret reference. Generate a strong value with `openssl rand -hex 32`; do not commit it.
- Set `LETSENCRYPT_EMAIL` in Dockhand to an address monitored for certificate notifications.
- Obtain a Pangolin Enterprise license. The Enterprise image does not activate itself; add the key in the server admin panel after startup.

## Deployment

When migrating from Pangolin Cloud, stop the old Cloud Site and application stacks before starting this stack. The old Site deployment also uses the `pangolin` Docker network name. If the stopped stack leaves an unused network behind, remove that network before starting the self-hosted core.

Deploy Pangolin first, then the Site connector, Pocket ID, and Uptime Kuma. The application stacks attach to the network created by Pangolin.

## First startup

Read the Pangolin container logs for the initial setup token. Open `https://pangolin.imkavin.dev/auth/initial-setup` and use the token to create the administrator account. Activate the Enterprise license from the server admin panel; keep the license key out of Git.

After setup, verify the Site connector and application routes. The legacy Cloud Site definition remains in the repository for reference, but must not run alongside this stack.

## Authentication-page styling

The dashboard sign-in page uses `BRANDING_AUTH_PAGE_CUSTOM_CSS` in the Compose environment. Organization and resource sign-in pages have separate branding fields under **Authentication Pages**; scope their CSS with `.branded-auth-surface`.

## Backups

Back up the runtime state under `config/db/`, `config/key`, and `config/letsencrypt/`. These paths are excluded from Git.
