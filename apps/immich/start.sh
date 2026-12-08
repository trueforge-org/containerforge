#!/usr/bin/env bash

: "${DB_PASSWORD:=PLACEHOLDER-set-a-real-db-password}"

mkdir -p /config/data /tmp/immich

cd /app/immich/server
# UNVERIFIED: the entry point (node dist/main.js) must be confirmed from the v3.4.2 source before the first run.
exec tini -- node dist/main.js
