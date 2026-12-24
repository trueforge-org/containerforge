#!/usr/bin/env bash
# Runs the TubeSync Django project with gunicorn.
# /config is empty at container start; the writable dirs the app needs are created here on first start.

set -euo pipefail

mkdir -p /config/tubesync /config/state /config/tasks /tmp/cache

# Use DJANGO_SECRET_KEY when it is set. Otherwise use a key stored in /config and generated once.
if [ -z "${DJANGO_SECRET_KEY:-}" ]; then
    if [ ! -s /config/.django_secret_key ]; then
        (umask 077 && openssl rand -hex 32 > /config/.django_secret_key)
    fi
    DJANGO_SECRET_KEY="$(cat /config/.django_secret_key)"
fi
export DJANGO_SECRET_KEY

cd /app/tubesync/tubesync || exit 1

# Migrations run on every start. The SQLite database lives in /config.
# Run them in the background so gunicorn can start serving immediately;
# the port must open before the long migration finishes.
/app/venv/bin/python manage.py migrate --noinput &

exec /app/venv/bin/gunicorn tubesync.wsgi:application --bind "0.0.0.0:${LISTEN_PORT:-4848}"
