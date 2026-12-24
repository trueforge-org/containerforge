#!/usr/bin/env bash
set -euo pipefail

# Upstream uses an empty variable as the value instead of its own default. An empty CIDR list then fails every request.
for var in "${!PASTEY_@}"; do
  if [ -z "${!var}" ]; then
    unset "$var"
  fi
done

export PASTEY_DATA_DIRECTORY="${PASTEY_DATA_DIRECTORY:-/config/data}"
export PASTEY_LISTEN_ADDRESS="${PASTEY_LISTEN_ADDRESS:-0.0.0.0}"

# Seed only the data directory on /config; nothing is written under /app.
mkdir -p "${PASTEY_DATA_DIRECTORY}"

# app.py imports the pastey package relative to the working directory.
cd /app/pastey
exec /usr/local/bin/python app.py
