#!/usr/bin/env bash
set -euo pipefail

# Without a token the bot cannot connect, so stay up idle instead of crashing in a loop.
if [[ -z "${DISCORD_TOKEN:-}" ]]; then
    echo "[promcord] DISCORD_TOKEN is not set; the bot cannot connect to Discord. Idling." >&2
    exec sleep infinity
fi

# /app is read-only at runtime, so JVM temp files go to /tmp.
exec java -Djava.io.tmpdir=/tmp -jar /app/promcord/promcord.jar
