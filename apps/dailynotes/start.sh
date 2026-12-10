#!/usr/bin/env bash

# Mirrors upstream run.sh (verify, migrate, verify migrations, uvicorn on 0.0.0.0:8000)
# but calls the bundled venv explicitly so PATH does not matter. Writes only to /config and /tmp.
mkdir -p /config
cd /app || exit 1

if [ -f /config/.env ]; then
  set -a
  # shellcheck disable=SC1091
  . /config/.env
  set +a
fi

/app/venv/bin/python verify_env.py || exit 1

if [ -f /config/.env ]; then
  set -a
  # shellcheck disable=SC1091
  . /config/.env
  set +a
fi

/app/venv/bin/alembic -c migrations/alembic.ini upgrade head || exit 1
/app/venv/bin/python verify_data_migrations.py || exit 1

exec /app/venv/bin/uvicorn server:app --host 0.0.0.0 --port 8000 --timeout-keep-alive 0
