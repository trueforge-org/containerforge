#!/usr/bin/env bash
set -euo pipefail

mkdir -p /config

# Seed the config once. Never overwrite existing user state.
if [ ! -f /config/config.yaml ]; then
  cp /defaults/config.yaml /config/config.yaml
fi

cd /config
exec /app/filebrowser --config /config/config.yaml "$@"
