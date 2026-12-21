#!/usr/bin/env bash
set -euo pipefail

# Persistent state lives under /config. Nothing is seeded: the server creates its own database on first start.
mkdir -p /config /config/metadata

# The React client rewrites its base path in .next and writes the Next cache there on start,
# so run a fresh copy from /tmp, as /app is read-only.
rm -rf /tmp/client-react
cp -a /app/audiobookshelf/client-react /tmp/client-react
export REACT_CLIENT_PATH=/tmp/client-react

cd /app/audiobookshelf
# UNVERIFIED: the server must listen on all interfaces at the tag (check the listen call). Add HOST=0.0.0.0 only if the server reads it.
exec node dist-server/index.js
