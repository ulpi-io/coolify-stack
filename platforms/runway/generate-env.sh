#!/usr/bin/env bash
set -euo pipefail
umask 077
output=""
shared_env=""
while (($#)); do
  case "$1" in
    --output) output=$2; shift 2 ;;
    --shared-env) shared_env=$2; shift 2 ;;
    *) echo "Usage: $0 --output FILE" >&2; exit 2 ;;
  esac
done
[[ -n "$output" && ! -e "$output" ]] || { echo "Specify a new output file" >&2; exit 1; }
[[ -z "$shared_env" ]] || grep -qx "PLATFORM_SLUG=runway" "$shared_env"
mkdir -p "$(dirname "$output")"
owner_password=$(openssl rand -hex 32)
runtime_password=$(openssl rand -hex 32)
cat > "$output" <<EOF
PLATFORM_SLUG=runway
SHARED_NETWORK_NAME=ogg-shared
APP_URL=https://www.opengrowth.fyi
API_PUBLIC_URL=https://api.opengrowth.fyi
RUNWAY_MIGRATION_DATABASE_URL=postgresql://runway_owner:$owner_password@postgresql:5432/runway
RUNWAY_DATABASE_URL=postgresql://runway:$runtime_password@postgresql:5432/runway
RUNWAY_API_TOKEN=$(openssl rand -hex 32)
RUNWAY_AUTH_SECRET=$(openssl rand -hex 32)
RUNWAY_SMTP_URL=
RUNWAY_EMAIL_FROM=
GIT_AUTH_TOKEN=
EOF
chmod 600 "$output"
echo "Generated $output (secrets not displayed)."
