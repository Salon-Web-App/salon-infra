# Homelab stack

Runs the app on the [homelab server](../ansible). Images are pinned by digest
and `deploy.sh` checks their cosign signature before anything starts.

| File                  | What it does                             |
| --------------------- | ---------------------------------------- |
| `compose.yml`         | the stack                                |
| `nginx.conf`          | routing, real client IP from cloudflared |
| `secrets.example.env` | names of the secrets the stack needs     |
| `compose.sh`          | `docker compose` with the secrets loaded |
| `deploy.sh`           | verify signatures, pull, migrate, start  |

Secrets are not in this repo. They are on the server in
`/etc/salon/secrets.enc.env`, encrypted with the age key next to it.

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
sops encrypt --filename-override secrets.enc.env secrets.example.env > /etc/salon/secrets.enc.env
```

Edit them, also for later changes:

```bash
SOPS_AGE_KEY_FILE=/etc/salon/age.key sops edit /etc/salon/secrets.enc.env
```

Keep a copy of both files off the server, in different places.

Changing `POSTGRES_PASSWORD` later needs an `ALTER USER` in the database too.

## Admin user

```bash
./compose.sh run --rm -e ADMIN_EMAIL -e ADMIN_PASSWORD migrate node prisma/seed.js
```
