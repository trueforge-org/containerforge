#!/usr/bin/env bash
set -euo pipefail

# Config-file mode when a non-empty config exists; otherwise env mode (FRITZ_* vars).
# Without credentials the exporter exits 1, so idle and log instead of crash-looping.
CONFIG_FILE="${FRITZ_CONFIG_FILE:-/config/config.yaml}"

if [ ! -f /config/config.example.yaml ]; then
  cp /defaults/config.example.yaml /config/config.example.yaml
fi

if [ -s "${CONFIG_FILE}" ]; then
  echo "Using config file ${CONFIG_FILE}"
  exec /app/venv/bin/python -m fritzexporter --config "${CONFIG_FILE}" "$@"
fi

if [ -z "${FRITZ_USERNAME:-}" ] || { [ -z "${FRITZ_PASSWORD:-}" ] && [ -z "${FRITZ_PASSWORD_FILE:-}" ]; }; then
  echo "No ${CONFIG_FILE} and no FRITZ_USERNAME/FRITZ_PASSWORD(_FILE): not configured, idling. See /config/config.example.yaml." >&2
  echo "avm-exporter started in idle mode: container is ready, add credentials and restart to start the exporter on port 9787."
  exec sleep infinity
fi

exec /app/venv/bin/python -m fritzexporter "$@"
