#!/usr/bin/env bash
set -eu

# All writable state lives under /config. Nothing is written to /app.
mkdir -p /config/conf /config/userdata/logs /config/userdata/backup /config/addons

# Seed the default conf only when it is empty, never overwrite user state
if [ -z "$(ls -A /config/conf 2>/dev/null)" ]; then
  cp -a /defaults/conf/. /config/conf/
fi

# Karaf reads KARAF_ETC=$OPENHAB_USERDATA/etc and aborts if it is missing
if [ ! -d /config/userdata/etc ]; then
  cp -a /defaults/userdata/etc /config/userdata/etc
fi

cd /app/openhab

# Karaf with no argument opens the interactive console, which exits on EOF without a TTY.
# "run" keeps Karaf in the foreground with no local console and logs to stdout.
exec ./start.sh run
