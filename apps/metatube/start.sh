#!/usr/bin/env bash
set -euo pipefail

# State lives in /config (SQLite database, migrations). Media output goes to /downloads.
mkdir -p /config /config/migrations /downloads

export PORT="${PORT:-5000}"
export HOST="${HOST:-0.0.0.0}"
export DATABASE_URL="${DATABASE_URL:-sqlite:////config/app.db}"
export DOWNLOADS="${DOWNLOADS:-/downloads}"
export FFMPEG="${FFMPEG:-/usr/bin}"

cd /app/metatube/src
# The entry point is metatube:main in src/metatube (no metatube.py upstream). config.py and youtubesearch are in src/, so run from there.
exec /app/venv/bin/python -c "import metatube; metatube.main()"
