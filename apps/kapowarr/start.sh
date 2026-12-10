#!/usr/bin/env bash
set -euo pipefail

export TMPDIR=/tmp

mkdir -p /config

mkdir -p /tmp/kapowarr-downloads

# Kapowarr defaults the database, logs and temp downloads to folders under /app,
# which is read-only at runtime. Point them at /config (persistent) and /tmp (scratch).
cd /app/kapowarr
exec /app/venv/bin/python /app/kapowarr/Kapowarr.py \
  --DatabaseFolder /config \
  --LogFolder /config \
  --TempDownloadFolder /tmp/kapowarr-downloads
