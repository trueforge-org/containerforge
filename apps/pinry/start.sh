#!/usr/bin/env bash
# Runs the Pinry Django project with gunicorn, behind nginx on port 8000.
# /config is empty at container start; the writable dirs the app needs are created here on first start.
set -euo pipefail

mkdir -p /config/media /config/db /tmp/nginx

# Use SECRET_KEY when it is set. Otherwise use a key stored in /config and generated once.
if [ -z "${SECRET_KEY:-}" ]; then
    if [ ! -s /config/.secret_key ]; then
        (umask 077 && openssl rand -hex 32 > /config/.secret_key)
    fi
    SECRET_KEY="$(cat /config/.secret_key)"
fi
export SECRET_KEY

cd /app/pinry
/app/venv/bin/python manage.py migrate --noinput

# Run both servers as children. When one of them stops, stop the other and exit, so the container never runs half dead.
/app/venv/bin/gunicorn --bind unix:/tmp/gunicorn.sock --workers 4 --capture-output pinry.wsgi:application &
GUNICORN_PID=$!
nginx -e stderr -c /defaults/nginx.conf -g 'daemon off;' &
NGINX_PID=$!

stopping=0
trap 'stopping=1; kill -TERM "$NGINX_PID" "$GUNICORN_PID" 2>/dev/null || true' TERM INT

wait -n || true
if [ "$stopping" -eq 1 ]; then
    wait || true
    exit 0
fi

echo "nginx or gunicorn stopped unexpectedly, stopping the container" >&2
kill -TERM "$NGINX_PID" "$GUNICORN_PID" 2>/dev/null || true
wait || true
exit 1
