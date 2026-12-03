#!/usr/bin/env bash

set -euo pipefail

mkdir -p /config /tmp/songkong
export HOME=/config

cd /app

# If it does not, copy its java command here and exec that instead.
exec ./songkongremote.sh
