#!/usr/bin/env bash

mkdir -p /config /config/logs

cd /app || exit 1
exec /app/venv/bin/python /app/api.py -l /config/logs/
