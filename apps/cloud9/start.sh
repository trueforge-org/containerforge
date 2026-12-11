#!/usr/bin/env bash

mkdir -p /config/code /tmp/c9

export HOME=/tmp

cd /app/cloud9 || exit 1

exec node server.js -w /config/code --listen 0.0.0.0 --port 8000 -a :
