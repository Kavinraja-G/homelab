# OpenGym

Flux installs the OpenGym Helm chart from the upstream `v1.4.5` tag. Accounts, passkeys, workouts, and uploads are stored on the `opengym-data` PVC (`openebs-hostpath`, 2 GiB). A daily job backs it up to R2.

## Access and first account

The app is configured for `https://gym.imkavin.dev`. In Pangolin, create a **Private HTTP/HTTPS** resource on the existing Newt site:

- Hostname: `gym.imkavin.dev`
- Destination: `http://opengym.opengym.svc.cluster.local:80`
- Enable TLS and grant access to the Pangolin Client VPN user

Only authorized devices connected through the Pangolin client can access the app. The hostname may also resolve publicly for certificate issuance; visitors without the client see Pangolin's placeholder page, not OpenGym. Keep the hostname stable because passkeys are bound to it. See Pangolin's [Private HTTP/HTTPS resource documentation](https://docs.pangolin.net/manage/resources/private/private-http).

On Pangolin client devices, enable **Override DNS (Enable Aliases)** and leave **Match Domains** empty or include `imkavin.dev`. Browser Secure DNS / DNS-over-HTTPS should use the system resolver or be disabled so `gym.imkavin.dev` resolves through Pangolin.

`FIRST_USER_ADMIN=1` makes the first registered profile an administrator, and `ALLOW_GUEST=0` disables guest mode. `PASSWORD_LOGIN=1` enables password sign-in alongside passkeys; use a unique password stored in a password manager.

Signup is open during bootstrap. Expose the Pangolin route only when ready to create the owner profile. After creating the owner account, set `api.env.INVITE_ONLY` to `"1"` in `helmrelease.yaml` and let Flux reconcile to require invite codes for new profiles.

## Backups

[backup.yaml](backup.yaml) archives the whole data directory at 07:00 IST, uploads it to `backups/opengym/` in R2 and deletes archives older than 7 days.

It needs these Bitwarden secrets: `backup-r2-access-key-id`, `backup-r2-secret-access-key` and `backup-r2-endpoint`.

The `OpenGymBackupStale` alert ([rule](prometheus-rule.yaml)) posts to Slack after 30 hours without a successful backup.

Run a backup now:

```bash
kubectl create job -n opengym --from=cronjob/opengym-backup opengym-backup-manual
kubectl logs -n opengym -f job/opengym-backup-manual
```

To restore, download an archive, stop openGym, and unpack it over the volume:

```bash
flux suspend helmrelease opengym -n opengym
kubectl scale deployment opengym -n opengym --replicas=0
kubectl run restore -n opengym --image=busybox --restart=Never --overrides='{"spec":{"containers":[{"name":"restore","image":"busybox","command":["sleep","3600"],"volumeMounts":[{"name":"data","mountPath":"/data"}]}],"volumes":[{"name":"data","persistentVolumeClaim":{"claimName":"opengym-data"}}]}}'
kubectl wait -n opengym --for=condition=Ready pod/restore
kubectl exec -i -n opengym restore -- tar xzf - -C / < opengym-YYYY-MM-DD-HHMM.tar.gz
kubectl delete pod restore -n opengym
kubectl scale deployment opengym -n opengym --replicas=1
flux resume helmrelease opengym -n opengym
```
