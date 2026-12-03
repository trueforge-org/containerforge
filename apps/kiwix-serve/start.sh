#!/usr/bin/env bash
set -euo pipefail

export HOME=/config
cd /config

# Optional ZIM download, only when the file is not already in /config.
# UNVERIFIED: curl must exist in the ubuntu base image.
if [ -n "${DOWNLOAD:-}" ]; then
    zim="/config/$(basename "${DOWNLOAD}")"
    if [ ! -s "${zim}" ]; then
        curl -fsSL -o "${zim}.part" "${DOWNLOAD}"
        mv "${zim}.part" "${zim}"
    fi
fi

shopt -s nullglob
zims=(/config/*.zim)
if [ "${#zims[@]}" -eq 0 ]; then
    # Empty /config: serve an empty library so the server starts. ZIM files added later are picked up on restart.
    library="/config/library.xml"
    if [ ! -s "${library}" ]; then
        printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' '<library version="20110515">' '</library>' > "${library}.part"
        mv "${library}.part" "${library}"
    fi
    # Foreground server, PID 1 via exec.
    exec kiwix-serve --port="${PORT:-8080}" --library "${library}"
fi

# Foreground server, PID 1 via exec. UNVERIFIED: default bind address is all interfaces.
exec kiwix-serve --port="${PORT:-8080}" "${zims[@]}"
