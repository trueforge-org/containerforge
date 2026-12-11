#!/usr/bin/env bash
set -euo pipefail

# Seed /config/venv from the prebuilt /app/venv only when it is missing or empty. /app stays read-only.
if [ ! -d /config/venv ] || [ -z "$(ls -A /config/venv 2>/dev/null)" ]; then
    echo "[start.sh] Seeding /config/venv from /app/venv"
    rm -rf /config/venv
    mkdir -p /config
    cp -R /app/venv /config/venv
fi

mkdir -p /config/data

# Register the Red instance once. Its metadata lives under HOME (/config), its data under /config/data.
if ! /config/venv/bin/redbot --list-instances 2>/dev/null | grep -qx "red"; then
    /config/venv/bin/redbot-setup --no-prompt --instance-name red --data-path /config/data --backend json
fi

# Pass TOKEN through the environment only (RED_TOKEN), never on the command line (process list).
if [ -z "${TOKEN:-}" ]; then
    echo "[start.sh] TOKEN is not set, Red cannot log in to Discord. Set TOKEN to a bot token." >&2
    exit 1
fi
export RED_TOKEN="${TOKEN}"

args=(red --no-prompt)
if [ -n "${OWNER:-}" ]; then
    args+=(--owner "${OWNER}")
fi
args+=(--prefix "${PREFIX:-!}")
exec /config/venv/bin/redbot "${args[@]}"
