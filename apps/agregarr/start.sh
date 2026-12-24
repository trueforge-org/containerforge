#!/usr/bin/env bash
set -eu

# /config holds the custom fonts. /app/config is a build-time symlink to /config.
mkdir -p /config/fonts
# The app reports /config as not mounted when this file exists. Older images created it.
rm -f /config/DOCKER

cd /app
export NODE_ENV=production
exec node dist/index.js
