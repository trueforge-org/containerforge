#!/usr/bin/env bash
set -euo pipefail

# Persistent state lives in /config. Caches are kept there as well (plan.md section 7, open decision).
mkdir -p /config/cache /config/playlists /config/podcasts

export GONIC_LISTEN_ADDR="${GONIC_LISTEN_ADDR:-0.0.0.0:4747}"
export GONIC_DB_PATH="${GONIC_DB_PATH:-/config/gonic.db}"
export GONIC_MUSIC_PATH="${GONIC_MUSIC_PATH:-/music}"
export GONIC_CACHE_PATH="${GONIC_CACHE_PATH:-/config/cache}"
export GONIC_PODCAST_PATH="${GONIC_PODCAST_PATH:-/config/podcasts}"
export GONIC_PLAYLISTS_PATH="${GONIC_PLAYLISTS_PATH:-/config/playlists}"

# gonic exits when its music dir does not exist. /music is a user mount and the rootfs is read-only,
# so when nothing is mounted there, use an empty library directory under /config instead.
if [ ! -d "${GONIC_MUSIC_PATH}" ]; then
  export GONIC_MUSIC_PATH=/config/music
  mkdir -p "${GONIC_MUSIC_PATH}"
fi

exec /app/gonic/gonic
