#!/usr/bin/env bash
# Upstream runs nodemon (a dev tool) as the entrypoint. Plain node is used so the server is PID 1 and gets signals.
# If it does, that path must be under /tmp, because /app is read-only.
set -eu

mkdir -p /tmp/home /tmp/platformio

cd /app/tasmocompiler
exec node server/app.js
