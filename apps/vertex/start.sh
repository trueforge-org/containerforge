#!/usr/bin/env bash
set -euo pipefail

b=/app/vertex/app/config_backup

# data folders the app writes to (mkdir -p is idempotent)
mkdir -p /config/{db,logs,torrents,config} \
  /config/data/{client,server,push,script,irc,race,site,setting,douban/set} \
  /config/data/rss /config/data/rule/{delete,rss,race,raceSet,link} \
  /config/data/watch/set

# seed only when missing, never overwrite user state
[ -f /config/db/sql.db ] || cp "$b/sql.db" /config/db/sql.db
if [ ! -f /config/config/config.yaml ]; then
  cp "$b"/*.yaml /config/config/
  cp /config/config/config.example.yaml /config/config/config.yaml
fi

# json seeds the app reads at startup (setting.json is read before anything else)
[ -f /config/data/setting.json ] || cp "$b/setting.json" /config/data/setting.json
[ -f /config/data/link-mapping.json ] || echo '{}' > /config/data/link-mapping.json
[ -f /config/data/bulk-link-history.json ] || echo '{}' > /config/data/bulk-link-history.json
for f in torrent-history-setting torrent-mix-setting site-push-setting torrent-push-setting proxy; do
  [ -f "/config/data/setting/$f.json" ] || cp "$b/$f.json" "/config/data/setting/$f.json"
done
# upstream refreshes the logger config on every start
cp "$b/logger.yaml" /config/config/logger.yaml

export PORT="${PORT:-3000}"
export REDISPORT="${REDISPORT:-6379}"

# local redis only, data under /tmp so the rootfs stays read-only
redis-server --bind 127.0.0.1 --port "${REDISPORT}" --dir /tmp --daemonize yes

cd /app/vertex || exit 1
exec node app/app.js
