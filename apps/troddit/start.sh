#!/usr/bin/env bash
set -euo pipefail

export PORT="${PORT:-3000}"
# Bind all interfaces explicitly, so the container hostname does not decide the Next bind address.
export HOSTNAME="0.0.0.0"
export NODE_ENV=production
export NEXT_TELEMETRY_DISABLED=1
# Next's internal render worker listens on "localhost" and is dialed at 127.0.0.1. Node 17+ resolves
# localhost to ::1 first, so resolve IPv4 first to keep both ends on the same address.
export NODE_OPTIONS="${NODE_OPTIONS:-} --dns-result-order=ipv4first"

# The app keeps no state in /config, so an empty /config needs no seeding.
cd /app/troddit
exec node server.js "$@"
