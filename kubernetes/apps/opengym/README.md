# OpenGym

Flux installs the OpenGym Helm chart from the upstream `v1.4.5` tag. The chart keeps
accounts, passkeys, workouts, and uploads on the `opengym-data` PVC (`openebs-hostpath`,
2 GiB); this data is not backed up automatically.

## Access and first account

The app is configured for `https://gym.imkavin.dev`. Add a Pangolin route for that hostname
to `http://192.168.20.152:80`; TLS terminates at Pangolin. Keep the hostname stable because
passkeys are bound to it.

`FIRST_USER_ADMIN=1` makes the first registered profile an admin, and `ALLOW_GUEST=0`
disables guest mode. `PASSWORD_LOGIN=1` enables regular password sign-in alongside
passkeys, so you can use a unique generated password saved in your password manager.
Signup is open during bootstrap, so only expose the Pangolin route when you are ready to
create the owner profile. Sign up as the owner promptly, then set `api.env.INVITE_ONLY`
to `"1"` in `helmrelease.yaml` and let Flux reconcile to require invite codes for new
profiles.

