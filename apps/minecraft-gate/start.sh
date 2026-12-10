#!/usr/bin/env bash
set -euo pipefail

mkdir -p /config /tmp/gate-cache
cd /config

# (it may generate a default config). Check the Gate docs or `gate --help` on the built image before
# adding a seeded default under /defaults/ with `cp -n`.
exec /app/gate "$@"
