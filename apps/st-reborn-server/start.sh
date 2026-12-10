#!/usr/bin/env bash

# Writes only to /config. Nothing is written under /app.
mkdir -p /config/logs

cd /config || exit 1

exec /app/st-server/SkyrimTogetherServer
