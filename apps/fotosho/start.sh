#!/usr/bin/env bash

# /config starts empty, so the library and thumbnail folders live there by default
export PHOTO_PATH="${PHOTO_PATH:-/config/photos}"
export THUMBNAIL_PATH="${THUMBNAIL_PATH:-/config/thumbnails}"
mkdir -p /config/data "${PHOTO_PATH}" "${THUMBNAIL_PATH}"

# UID 568 cannot bind port 80, so listen on 8080 (the server reads PORT)
export PORT="${PORT:-8080}"

cd /app/fotosho || exit 1
exec node index.js
