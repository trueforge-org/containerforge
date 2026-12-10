#!/usr/bin/env bash
set -euo pipefail

export HOME=/config

mkdir -p /config

# Seed config only when missing. Never overwrite user state.
if [ ! -f /config/config.yml ]; then
    cp /defaults/config.yml /config/config.yml
fi

export INVIDIOUS_CONFIG_FILE=/config/config.yml

# UNVERIFIED: upstream rewrites the DB host to invidious-db with sed. Apply DB host and password
# from the environment on every start, and keep them out of the process list.

cd /app/invidious
exec ./invidious
