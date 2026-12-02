#!/usr/bin/env bash
set -euo pipefail

# Persistent state: SQLite database under /config (DB_URL in the Dockerfile).
mkdir -p /config/db

# Bundled Redis: ephemeral (no persistence), localhost only, state in /tmp.
mkdir -p /tmp/redis
redis-server \
    --dir /tmp/redis \
    --save "" \
    --appendonly no \
    --bind 127.0.0.1 \
    --port 6379 \
    --pidfile /tmp/redis/redis.pid \
    --daemonize yes

# Encryption key for stored credentials. The app refuses to start without SECRET_ENCRYPTION_KEY (64 hex chars).
# When it is not set, generate it once and keep it in /config so saved secrets stay readable after a restart.
if [[ -z "${SECRET_ENCRYPTION_KEY:-}" ]]; then
    KEY_FILE=/config/secret-encryption-key
    if [[ ! -s "${KEY_FILE}" ]]; then
        umask 077
        openssl rand -hex 32 > "${KEY_FILE}"
    fi
    SECRET_ENCRYPTION_KEY="$(cat "${KEY_FILE}")"
    export SECRET_ENCRYPTION_KEY
fi

# UNVERIFIED: the upstream scripts/run.sh (not read) renders nginx.conf and may
# generate AUTH_SECRET with openssl. Neither step is reproduced here yet.
# The release tarball keeps the Next.js standalone layout: server.js is at apps/nextjs/server.js.
# UNVERIFIED: env names (PORT, HOSTNAME) are not checked against the app.
# UNVERIFIED: Next.js writes .next/cache under /app, which is read-only at runtime.
cd /app/homarr/apps/nextjs
export PORT=7575
export HOSTNAME=0.0.0.0
exec node /app/homarr/apps/nextjs/server.js
