# OpenGym

Flux installs the OpenGym Helm chart from the upstream `v1.4.5` tag. Accounts, passkeys, workouts, and uploads are stored on the `opengym-data` PVC (`openebs-hostpath`, 2 GiB). This data is not backed up automatically.

## Access and first account

The app is configured for `https://gym.imkavin.dev`. In Pangolin, create a **Private HTTP/HTTPS** resource on the existing Newt site:

- Hostname: `gym.imkavin.dev`
- Destination: `http://opengym.opengym.svc.cluster.local:80`
- Enable TLS and grant access to the Pangolin Client VPN user

Only authorized devices connected through the Pangolin client can access the app. The hostname may also resolve publicly for certificate issuance; visitors without the client see Pangolin's placeholder page, not OpenGym. Keep the hostname stable because passkeys are bound to it. See Pangolin's [Private HTTP/HTTPS resource documentation](https://docs.pangolin.net/manage/resources/private/private-http).

On Pangolin client devices, enable **Override DNS (Enable Aliases)** and leave **Match Domains** empty or include `imkavin.dev`. Browser Secure DNS / DNS-over-HTTPS should use the system resolver or be disabled so `gym.imkavin.dev` resolves through Pangolin.

`FIRST_USER_ADMIN=1` makes the first registered profile an administrator, and `ALLOW_GUEST=0` disables guest mode. `PASSWORD_LOGIN=1` enables password sign-in alongside passkeys; use a unique password stored in a password manager.

Signup is open during bootstrap. Expose the Pangolin route only when ready to create the owner profile. After creating the owner account, set `api.env.INVITE_ONLY` to `"1"` in `helmrelease.yaml` and let Flux reconcile to require invite codes for new profiles.
