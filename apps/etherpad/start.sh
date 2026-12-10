#!/usr/bin/env bash
set -euo pipefail

# Persistent state lives under /config. /app is read-only at runtime.
mkdir -p /config

# Seed settings.json only when missing. Existing user state is never overwritten.
# The packaged dist hardcodes the dirty DB under var/. Point it at the sqlite DB_TYPE / DB_FILENAME
# that settings.yaml defines, and let Etherpad resolve those from the environment at load time.
if [ ! -s /config/settings.json ]; then
  sed \
    -e 's|"dbType": "dirty"|"dbType": "${DB_TYPE:sqlite}"|' \
    -e 's|"filename": "var/dirty.db"|"filename": "${DB_FILENAME:/config/etherpad.sq3}"|' \
    /app/etherpad/settings.json.dist > /config/settings.json
fi

# var/ is /config/var through the symlink made at build time. A fresh install has no plugins,
# so seed an empty plugin list. Without it Etherpad runs a pnpm migration that the image does not ship.
mkdir -p /config/var
if [ ! -s /config/var/installed_plugins.json ]; then
  printf '{"plugins":[]}\n' > /config/var/installed_plugins.json
fi

# UNVERIFIED: the server entry file, the --settings flag and the var/ write location for the packaged 3.3.22 layout.
# The upstream image runs: cd src && node --require tsx/cjs node/server.ts
cd /app/etherpad/src
exec node --require tsx/cjs node/server.ts --settings /config/settings.json
