#!/usr/bin/env bash


mkdir -p /config

if [[ -z "${DISCORD_TOKEN:-}" ]]; then
    echo "DISCORD_TOKEN is not set; Muse cannot connect to Discord. Idling." >&2
    exec sleep infinity
fi

cd /app/muse || exit 1
exec tini -- node --enable-source-maps dist/scripts/migrate-and-start.js
