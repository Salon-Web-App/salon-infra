#!/usr/bin/env bash
# verify, pull, start. run as root
set -euo pipefail
cd "$(dirname "$0")"
export SOPS_AGE_KEY_FILE="${SOPS_AGE_KEY_FILE:-/etc/salon/age.key}"
export SECRETS_FILE="${SECRETS_FILE:-/etc/salon/secrets.enc.env}"

org=https://github.com/Salon-Web-App
issuer=https://token.actions.githubusercontent.com

if sops decrypt "$SECRETS_FILE" | grep '=CHANGE_ME$' >/dev/null; then
  echo "$SECRETS_FILE still has CHANGE_ME values" >&2
  exit 1
fi

images=$(./compose.sh config --images | sort -u)
if grep -v '@sha256:' <<<"$images"; then
  echo "not pinned by digest" >&2
  exit 1
fi

for repo in salon-backend salon-frontend; do
  image=$(grep "^ghcr.io/salon-web-app/${repo}[:@]" <<<"$images")
  echo "verifying $image"
  # slow line to ghcr, default timeout is 3m
  cosign verify -t 10m \
    --certificate-identity "$org/$repo/.github/workflows/image.yml@refs/heads/main" \
    --certificate-oidc-issuer "$issuer" \
    "$image" >/dev/null
done

./compose.sh pull --quiet
./compose.sh up -d --remove-orphans --wait --wait-timeout 300
./compose.sh ps
