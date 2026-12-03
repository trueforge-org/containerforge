#!/usr/bin/env bash
set -euo pipefail

# Persistent state lives in /config. /app is read-only at runtime.
mkdir -p /config/feeds
cd /config

# yarnd (successor of twtd) stores data in ./data and ./yarn.db relative to the working directory.
exec /app/yarnd
