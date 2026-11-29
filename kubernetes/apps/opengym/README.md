# OpenGym

Flux installs the OpenGym Helm chart from the upstream `v1.4.5` tag. The chart keeps
accounts, passkeys, workouts, and uploads on the `opengym-data` PVC (`openebs-hostpath`,
2 GiB); this data is not backed up automatically.

## Access and first account

The app is configured for `https://gym.imkavin.dev`. In Pangolin, create a **Private
HTTP/HTTPS** resource (not a public resource) on the existing Newt site:

- Hostname: `gym.imkavin.dev`
- Destination: `http://opengym.opengym.svc.cluster.local:80`
- Enable TLS and grant access to your Pangolin Client VPN user

Pangolin serves the app only to authorized devices connected through the client. The
hostname may also resolve publicly for certificate issuance, but visitors without the
client see Pangolin's placeholder page, not OpenGym. Keep the hostname stable because
passkeys are bound to it. See Pangolin's [Private HTTP/HTTPS resource docs](https://docs.pangolin.net/manage/resources/private/private-http).

On Pangolin Client devices, enable **Override DNS (Enable Aliases)** and leave **Match
Domains** empty or include `imkavin.dev`. Browser Secure DNS / DNS-over-HTTPS should use
the system resolver or be disabled, so `gym.imkavin.dev` resolves through Pangolin.

`FIRST_USER_ADMIN=1` makes the first registered profile an admin, and `ALLOW_GUEST=0`
disables guest mode. `PASSWORD_LOGIN=1` enables regular password sign-in alongside
passkeys, so you can use a unique generated password saved in your password manager.
Signup is open during bootstrap, so only expose the Pangolin route when you are ready to
create the owner profile. Sign up as the owner promptly, then set `api.env.INVITE_ONLY`
to `"1"` in `helmrelease.yaml` and let Flux reconcile to require invite codes for new
profiles.

