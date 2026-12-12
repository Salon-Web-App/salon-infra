#!/usr/bin/env bash
# docker compose with the secrets loaded, run as root
set -euo pipefail
cd "$(dirname "$0")"
export SOPS_AGE_KEY_FILE="${SOPS_AGE_KEY_FILE:-/etc/salon/age.key}"
printf -v args ' %q' "$@"
exec sops exec-env "${SECRETS_FILE:-/etc/salon/secrets.enc.env}" "docker compose$args"
