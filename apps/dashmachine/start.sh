#!/usr/bin/env bash

mkdir -p /config/user_data/apps /config/user_data/backgrounds /config/user_data/icons
cp -r --update=none /app/dashmachine/seed/apps/. /config/user_data/apps/

cd /app/dashmachine || exit 1

exec /app/venv/bin/gunicorn --bind 0.0.0.0:5000 wsgi:app
