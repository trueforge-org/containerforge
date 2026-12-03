#!/usr/bin/env bash
set -euo pipefail

# and that it listens on 0.0.0.0:8000 rather than localhost, on the first run.
mkdir -p /config
cd /config

exec /app/static/static
