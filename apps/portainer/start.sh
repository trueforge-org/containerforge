#!/bin/sh
set -eu

if [ "${1:-}" = "/start.sh" ]; then
  shift
fi

# Persistent state lives in /config. /app is read-only at runtime, so scratch space goes to /tmp.
mkdir -p /config/portainer
export TMPDIR=/tmp

# Portainer finds its UI assets relative to the working directory, so run from /app.
cd /app
exec /app/portainer \
  --data /config/portainer \
  --bind 0.0.0.0:9000 \
  --bind-https 0.0.0.0:9443 \
  --tunnel-port 8000 \
  "$@"
