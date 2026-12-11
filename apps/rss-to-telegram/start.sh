#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${TOKEN:-}" || -z "${CHATID:-}" ]]; then
    echo "ERROR: TOKEN and CHATID must be set" >&2
    exit 1
fi

export REDIS_PORT="${REDIS_PORT:-6379}"

mkdir -p /config
cd /app
# start_bot.sh runs the prisma migrations, then starts node
exec ./start_bot.sh
