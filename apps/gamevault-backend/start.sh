#!/usr/bin/env bash
set -euo pipefail

# Env names as read by upstream src/configuration.ts; defaults keep all writes under /config.
export VOLUMES_FILES="${VOLUMES_FILES:-/config/files}"
export VOLUMES_MEDIA="${VOLUMES_MEDIA:-/config/media}"
export VOLUMES_LOGS="${VOLUMES_LOGS:-/config/logs}"
export DB_SYSTEM="${DB_SYSTEM:-POSTGRESQL}"
export DB_PORT="${DB_PORT:-5432}"
export DB_DATABASE="${DB_DATABASE:-gamevault}"
export DB_USERNAME="${DB_USERNAME:-gamevault}"
mkdir -p "${VOLUMES_FILES}" "${VOLUMES_MEDIA}" "${VOLUMES_LOGS}"

export SERVER_PORT="${SERVER_PORT:-8080}"

# UNVERIFIED: wait-and-retry for PostgreSQL (the backend exits without it); decide after reading source
cd /app/gamevault-backend
exec node dist/src/main.js
