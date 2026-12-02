#!/usr/bin/env bash

set -eu

# data paths are symlinked from /app into /config (links created at build time)
mkdir -p \
    /config/appdata \
    /config/users \
    /config/subscriptions \
    /config/audio \
    /config/video

cd /app

# Upstream `npm start` runs pm2-runtime (pm2.config.js, script ./app.js); it is dropped here
# so that node is PID 1 under exec.
exec node app.js
