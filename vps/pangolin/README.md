# Pangolin

This Dockhand stack runs the self-hosted Pangolin control plane, Gerbil, and Traefik. It creates the shared `pangolin` Docker network used by Pocket ID and Uptime Kuma.

## Before deploying

1. Point `pangolin.imkavin.dev` at the VPS public IP so the dashboard can obtain its certificate. Keep existing resource DNS records and the wildcard pointed at Pangolin Cloud until cutover; changing them early can interrupt existing Cloud routes.
2. Allow TCP ports `80` and `443`, and UDP ports `51820` and `21820` in both the VPS firewall and provider firewall. Port `51820` is for Newt site tunnels; `21820` is for Pangolin client relays.
3. In Dockhand, set `PANGOLIN_SERVER_SECRET` to a Bitwarden-backed secret reference. Generate a strong value locally with `openssl rand -hex 32`; do not commit it.
4. Set `LETSENCRYPT_EMAIL` in Dockhand to the email address for ACME certificate notifications.

## Replacing the Cloud Site stack

The existing Cloud Site stack also owns a Docker network named `pangolin`. Before deploying this stack, stop/remove the Cloud Site stack from Dockhand and stop the Pocket ID and Uptime Kuma stacks. This releases the old network so the self-hosted Pangolin stack can create and own it. If Docker leaves the old network behind, remove that unused `pangolin` network from Dockhand before starting the new core.

Start the Pangolin stack first, then redeploy Pocket ID and Uptime Kuma; both use the external `pangolin` network.

## First startup

Start the stack in Dockhand, then read the Pangolin container logs and copy the initial setup token. Open `https://pangolin.imkavin.dev/auth/initial-setup` and use the token to create the first administrator account.

After confirming the dashboard works, create the new site credentials and update the Kubernetes Newt configuration. Repoint `*.imkavin.dev` and any explicit resource records to the VPS, then verify the cluster and app routes. Keep the legacy Cloud Site definition in Git for rollback, but do not run it alongside this stack.

## Authentication page styling

The Pangolin dashboard login uses `BRANDING_AUTH_PAGE_CUSTOM_CSS` in the Compose environment. Organization and resource login pages have separate branding settings in Pangolin under **Authentication Pages**, including their own Custom CSS field.

Back up the runtime state under `config/db/`, `config/key`, and `config/letsencrypt/`. These are intentionally excluded from Git.
