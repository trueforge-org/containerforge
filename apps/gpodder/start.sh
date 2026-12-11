#!/usr/bin/env bash
set -euo pipefail

# gpodder keeps its state in GPODDER_HOME (/config) and downloads in GPODDER_DOWNLOAD_DIR (/downloads)
mkdir -p "${GPODDER_HOME:-/config}" "${GPODDER_DOWNLOAD_DIR:-/downloads}"

export XDG_CACHE_HOME=/tmp/cache
export HOME=/tmp

cd /tmp || exit 1

# The gpodder GUI needs a display, so run the headless gpo CLI: refresh feeds and download new episodes on a loop
while true; do
  /app/venv/bin/gpo update || true
  /app/venv/bin/gpo download || true
  sleep "${GPODDER_UPDATE_INTERVAL:-3600}"
done
