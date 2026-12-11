#!/usr/bin/env bash

DOMAIN="${DOMAIN:-truecharts.org}"
LISTEN="${LISTEN:-0.0.0.0:8080}"
LOG_LEVEL="${LOG_LEVEL:-info}"
PLUGIN_DIR="${PLUGIN_DIR:-/tmp/device-plugins}"

mkdir -p "${PLUGIN_DIR}"

# The plugin refuses to start without at least one device. On a first run with
# no device arguments and no config file, expose /dev/fuse as an optional path
# so the process starts on hosts where it is absent.
if [ "$#" -eq 0 ] && [ ! -f /config/config.yaml ]; then
  set -- --device '{"name": "fuse", "groups": [{"count": 1, "paths": [{"path": "/dev/fuse", "optional": true}]}]}'
fi

# --device specs are passed through as arguments ("$@")
exec /app/generic-device-plugin/generic-device-plugin \
  --domain "${DOMAIN}" \
  --listen "${LISTEN}" \
  --log-level "${LOG_LEVEL}" \
  --plugin-directory "${PLUGIN_DIR}" \
  "$@"
