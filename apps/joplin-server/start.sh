#!/usr/bin/env bash
set -euo pipefail

export APP_PORT="${APP_PORT:-22300}"
export NODE_ENV="${NODE_ENV:-production}"
export SQLITE_DATABASE="${SQLITE_DATABASE:-/config/db.sqlite}"

# Scratch and caches go to /tmp; nothing is written to /app.
export TMPDIR="${TMPDIR:-/tmp}"
export YARN_CACHE_FOLDER="${YARN_CACHE_FOLDER:-/tmp/yarn-cache}"

# /config is empty at first start; make sure the SQLite database directory exists.
mkdir -p "$(dirname "${SQLITE_DATABASE}")"

cd /app/joplin/packages/server
exec node dist/index.js
