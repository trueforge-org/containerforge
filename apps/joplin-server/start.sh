#!/usr/bin/env bash

export APP_PORT="${APP_PORT:-22300}"
export NODE_ENV="${NODE_ENV:-production}"

# Joplin rejects requests whose Host differs from APP_BASE_URL ("Invalid origin", HTTP 404), so
# the default must match the address the health probe uses. Set it to the public URL in real use.
export APP_BASE_URL="${APP_BASE_URL:-http://127.0.0.1:${APP_PORT}}"

# Scratch and caches go to /tmp; nothing is written to /app.
export TMPDIR="${TMPDIR:-/tmp}"
export YARN_CACHE_FOLDER="${YARN_CACHE_FOLDER:-/tmp/yarn-cache}"

# Joplin derives its log and temp dirs from the install dir (symlinked to /tmp), and the
# default SQLite database must live on the writable /config volume.
mkdir -p /tmp/joplin-logs /tmp/joplin-temp /config
export SQLITE_DATABASE="${SQLITE_DATABASE:-/config/db.sqlite}"

# The upstream image wraps the server in pm2; run node directly instead.
cd /app/joplin/packages/server
exec node dist/app.js
