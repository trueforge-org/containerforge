#!/usr/bin/env bash

# UNVERIFIED: data directory used by the app (njodb); create only what is confirmed
mkdir -p /config/data

# UID 568 cannot bind port 80, so listen on 8080 (the server reads PORT)
export PORT="${PORT:-8080}"

cd /app/fotosho || exit 1
exec node index.js
