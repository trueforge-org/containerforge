#!/usr/bin/env bash

set -eu

# data paths are symlinked from /app into /config (links created at build time)
mkdir -p \
    /config/appdata \
    /config/users \
    /config/subscriptions \
    /config/audio \
    /config/video

# youtube-dl bin dir is symlinked from /app into /config (links created at build time).
# Seed it with a copy of the bundled yt-dlp script and a details file so the app
# does not rewrite them at startup. Copy, not symlink: the app's updater writes through links.
mkdir -p /config/ytdl-bin
if [ ! -e /config/ytdl-bin/youtube-dl ]; then
    cp /app/venv/bin/yt-dlp /config/ytdl-bin/youtube-dl
    chmod 0755 /config/ytdl-bin/youtube-dl
fi
if [ ! -e /config/ytdl-bin/details ]; then
    echo '{"exec":"youtube-dl","path":"node_modules/youtube-dl/bin/youtube-dl"}' > /config/ytdl-bin/details
fi

cd /app

# Upstream `npm start` runs pm2-runtime (pm2.config.js, script ./app.js); it is dropped here
# so that node is PID 1 under exec.
exec node app.js
