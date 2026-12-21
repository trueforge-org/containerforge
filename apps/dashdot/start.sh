#!/usr/bin/env bash
# Since v8 dashdot keeps its config file (created on first start) under /config.

export DASHDOT_PORT="${DASHDOT_PORT:-3001}"
export DASHDOT_CONFIG_FILE="${DASHDOT_CONFIG_FILE:-/config/dashdot.yaml}"

cd /app/dashdot || exit 1
exec node server/dist/index.cjs
