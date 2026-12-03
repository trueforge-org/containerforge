#!/usr/bin/env bash
set -euo pipefail

CONFIG="/config/nntp2nntp.conf"
mkdir -p /config/logs /config/keys

# Seed the default config only when it is missing or empty
if [[ ! -s "${CONFIG}" ]]; then
    cp /defaults/nntp2nntp.conf "${CONFIG}"
fi

# The Python 3 port of upstream nntp2nntp.py runs in the foreground and logs to stdout.
exec /app/venv/bin/python /scripts/nntp2nntp.py "${CONFIG}"
