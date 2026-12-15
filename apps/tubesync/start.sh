#!/usr/bin/env bash
# Runs the TubeSync Django project with gunicorn.
# /config is empty at container start; the writable dirs the app needs are created here on first start.

set -euo pipefail

mkdir -p /config/tubesync /config/state /config/tasks /tmp/cache

cd /app/tubesync/tubesync || exit 1

# Migrations run on every start. The SQLite database lives in /config.
# Run them in the background so gunicorn can start serving immediately;
# the port must open before the long migration finishes.
/app/venv/bin/python manage.py migrate --noinput &

exec /app/venv/bin/gunicorn tubesync.wsgi:application --bind "0.0.0.0:${LISTEN_PORT:-4848}"
