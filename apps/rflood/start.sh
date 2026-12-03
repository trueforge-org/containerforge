#!/usr/bin/env bash
set -euo pipefail

# Persistent state only. Nothing is written to /app.
mkdir -p /config/rtorrent/session /config/flood

rtorrent -n -s /config/rtorrent/session &

exec /app/flood --host 0.0.0.0 --port 3000 --rundir /config/flood "$@"
