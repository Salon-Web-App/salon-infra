# Homelab stack

Runs the app on the [homelab server](../ansible). Images are pinned by digest
and `deploy.sh` checks their cosign signature before anything starts.

| File              | What it does                             |
| ----------------- | ---------------------------------------- |
| `compose.yml`     | the stack                                |
| `nginx.conf`      | routing, real client IP from cloudflared |
| `secrets.enc.env` | secrets, encrypted with SOPS and age     |
| `compose.sh`      | `docker compose` with the secrets loaded |
| `deploy.sh`       | verify signatures, pull, migrate, start  |

The age key is only on the server, in `/etc/salon/age.key`.

Run everything below as root (`sudo -i`) in `/opt/salon/infra/homelab/compose`.

## Deploy

```bash
git pull
./deploy.sh
```

To ship a new version, change the tag and digest in `compose.yml` in a PR. To
roll back, revert that PR and deploy again. Migrations are not rolled back.

## Secrets

First time:

```bash
sops encrypt --filename-override secrets.enc.env secrets.example.env > secrets.enc.env
SOPS_AGE_KEY_FILE=/etc/salon/age.key sops edit secrets.enc.env
```

Commit the encrypted file. The second command also works for later changes.
Changing `POSTGRES_PASSWORD` later needs an `ALTER USER` in the database too.

## Admin user

```bash
./compose.sh run --rm -e ADMIN_EMAIL -e ADMIN_PASSWORD migrate node prisma/seed.js
```
