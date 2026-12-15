#!/usr/bin/env bash
set -euo pipefail

# State lives in /config only. Caches go to /tmp.
mkdir -p /config/prefs /config/logs /tmp/lms-cache

cd /config
exec /usr/sbin/squeezeboxserver \
  --prefsdir /config/prefs \
  --logdir /config/logs \
  --cachedir /tmp/lms-cache \
  --httpport "${HTTP_PORT:-9000}"
