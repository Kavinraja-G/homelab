# DailyRill

[DailyRill](https://github.com/Kavinraja-G/DailyRill) is a feed reader. It runs as one copy with SQLite, and keeps everything on the `dailyrill-data` PVC (`openebs-hostpath`, 5 GiB). A daily job backs it up to R2.

Never run more than one replica: SQLite belongs to one server.

Always update the image in [deployment.yaml](deployment.yaml) and [backup.yaml](backup.yaml) together. A backup job with a newer version would upgrade the database under the running server.

## Secrets

[bw-secrets.yaml](bw-secrets.yaml) takes these from Bitwarden Secrets Manager:

| Secret name | Value |
| --- | --- |
| `dailyrill-base-url` | The address people use, with `https://` and without a path |
| `dailyrill-secret-key` | The output of `openssl rand -hex 32` |
| `dailyrill-oidc-client-secret` | Made by [infrastructure/auth](../../../infrastructure/auth/) |

It also uses the address of Pocket ID, like Grafana. Reloader restarts DailyRill when one of them changes. Better leave the first two as they are once people use it:

- Passkeys are bound to the address and do not move to another.
- The key encrypts the secrets of authenticator apps. With another key, their codes stop working; recovery codes and passkeys still work. The backups do not contain the key, so keep it in Bitwarden.

## Login with Pocket ID

The client is defined in [infrastructure/auth](../../../infrastructure/auth/), and only members of `homelab-admin` can use it.

DailyRill never matches accounts by name or email. Log in with the password once and choose **Connect Pocket ID** under Settings > Account. Someone without an account here is refused, because sign-up through Pocket ID is off.

## Backups

[backup.yaml](backup.yaml) runs at 07:15 IST. DailyRill makes a copy and checks it for damage while the server goes on. The job then uploads it to `backups/dailyrill/` in R2 and deletes archives older than 7 days. The last 3 copies also stay on the volume. If the job has not worked for three days, the server makes copies there by itself.

It uses the same Bitwarden secrets as the [OpenGym backup](../opengym/README.md#backups).

The `DailyRillBackupStale` alert ([rule](prometheus-rule.yaml)) posts to Slack after 30 hours without a successful backup.

Run a backup now:

```bash
kubectl create job -n dailyrill --from=cronjob/dailyrill-backup dailyrill-backup-manual
kubectl logs -n dailyrill -f job/dailyrill-backup-manual --all-containers
```

## Restore

The DailyRill image has no shell, so a helper pod reaches the files:

```bash
kubectl run files -n dailyrill --image=busybox --restart=Never --overrides='{"spec":{"securityContext":{"runAsUser":65532,"runAsGroup":65532,"fsGroup":65532},"containers":[{"name":"files","image":"busybox","command":["sleep","3600"],"volumeMounts":[{"name":"data","mountPath":"/data"}]}],"volumes":[{"name":"data","persistentVolumeClaim":{"claimName":"dailyrill-data"}}]}}'
kubectl wait -n dailyrill --for=condition=Ready pod/files
```

Download an archive from R2, stop DailyRill, and put the archive in place. The old database moves to `/data/before-restore`:

```bash
flux suspend kustomization apps
kubectl scale deployment dailyrill -n dailyrill --replicas=0
kubectl wait -n dailyrill --for=delete pod -l app.kubernetes.io/name=dailyrill
kubectl exec -i -n dailyrill files -- sh -ec 'cd /data; mkdir before-restore; mv dailyrill.db* before-restore/; gunzip > dailyrill.db' < dailyrill-YYYY-MM-DD-HHMM.db.gz
kubectl scale deployment dailyrill -n dailyrill --replicas=1
kubectl delete pod files -n dailyrill
flux resume kustomization apps
```

`apps` covers all applications, so do not leave it suspended.
