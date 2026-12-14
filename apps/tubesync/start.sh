#!/usr/bin/env bash
set -euo pipefail

mkdir -p /config/tubesync /config/state /config/downloads/cache /tmp/cache
cd /app/tubesync || exit 1

# Run migrations in the background so gunicorn starts immediately and the
# healthcheck passes quickly. The SQLite database lives in /config.
/app/venv/bin/python manage.py migrate --noinput &
MIGRATE_PID=$!

# Start gunicorn right away so the container becomes healthy before migrations
# finish; it serves requests while migrations complete.
exec /app/venv/bin/gunicorn tubesync.wsgi:application --bind "0.0.0.0:${LISTEN_PORT:-4848}"

# Wait for migrations to finish (kept for restart idempotency; not on the
# critical path since gunicorn is already serving).
wait "$MIGRATE_PID"
