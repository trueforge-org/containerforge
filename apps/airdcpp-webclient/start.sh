#!/usr/bin/env bash

mkdir -p /config /config/Downloads /config/Share

# Seed only missing files, never overwrite user state.
# web-users.json holds a placeholder admin (admin / PLACEHOLDER-change-me). Without a user the
# daemon prints "No valid configuration found" and exits 0. Change the password after first start.
for f in DCPlusPlus.xml web-server.json web-users.json; do
  [[ -s /config/$f ]] || cp /defaults/$f /config/$f
done

# -c overrides the portable dcppboot.xml (ConfigPath ./config/).
# UNVERIFIED: if paths still resolve under /app/airdcpp-webclient, remove dcppboot.xml in the Dockerfile.
exec /app/airdcpp-webclient/airdcppd -c=/config \
  --web-resources=/app/airdcpp-webclient/web-resources
