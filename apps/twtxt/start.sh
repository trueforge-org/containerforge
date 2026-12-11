#!/usr/bin/env bash
set -euo pipefail

# Persistent state lives in /config. /app is read-only at runtime.
mkdir -p /config/data /config/feeds /config/secrets
cd /config

# yarnd refuses to start without secrets. Generate them on first start and keep them in /config.
gen_secret() {
  local file="/config/secrets/$1"
  if [ ! -s "${file}" ]; then
    head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n' > "${file}"
  fi
  cat "${file}"
}

COOKIE_SECRET="${COOKIE_SECRET:-$(gen_secret cookie)}"
MAGICLINK_SECRET="${MAGICLINK_SECRET:-$(gen_secret magiclink)}"
API_SIGNING_KEY="${API_SIGNING_KEY:-$(gen_secret apisigning)}"

# yarnd (successor of twtd) stores data in ./data and ./yarn.db relative to the working directory.
exec /app/yarnd \
  --cookie-secret "${COOKIE_SECRET}" \
  --magiclink-secret "${MAGICLINK_SECRET}" \
  --api-signing-key "${API_SIGNING_KEY}"
