#!/usr/bin/env bash
set -euo pipefail

mkdir -p /config/node_modules /config/npm

cd /config
echo "Starting Homebridge on port 8581"
exec homebridge -U /config
