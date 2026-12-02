#!/usr/bin/env bash
set -euo pipefail

# Seed the config only when missing. Never overwrite user edits.
mkdir -p /config
[ -f /config/config.toml ] || cp /defaults/config.toml /config/config.toml

cd /config
exec /app/dispatch --dir=/config --address=0.0.0.0 --port=8080
