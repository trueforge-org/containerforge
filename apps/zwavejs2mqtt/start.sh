#!/usr/bin/env bash
set -euo pipefail

# /app is read-only at runtime. The store (settings, keys, backups) lives in /config.
export STORE_DIR="${STORE_DIR:-/config/store}"
export PORT="${PORT:-8091}"
mkdir -p "${STORE_DIR}"

# The release zip ships a standalone binary (no Node tree). The Dockerfile renames it to zwave-js-ui.
cd /app/zwave-js-ui
exec ./zwave-js-ui
