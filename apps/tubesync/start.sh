#!/usr/bin/env bash
set -euo pipefail

mkdir -p /config/tubesync /config/state /config/downloads/cache /tmp/cache
cd /app/tubesync || exit 1

# Migrations run on every start. The SQLite database lives in /config.
/app/venv/bin/python manage.py migrate --noinput

exec /app/venv/bin/gunicorn tubesync.wsgi:application --bind "0.0.0.0:${LISTEN_PORT:-4848}"
