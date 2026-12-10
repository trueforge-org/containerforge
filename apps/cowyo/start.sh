#!/usr/bin/env bash

export SQLITE_PATH="${SQLITE_PATH:-/config/cowyo2.sqlite3}"
mkdir -p "$(dirname "${SQLITE_PATH}")"

cd /config
exec /app/cowyo/cowyo
