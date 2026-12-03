#!/usr/bin/env bash
set -euo pipefail

mkdir -p /config
cd /app/twonky

# Appdata (database, twonkyserver.ini, logs) goes to /config. The install directory stays read-only.
exec ./twonkyserver -appdata /config
