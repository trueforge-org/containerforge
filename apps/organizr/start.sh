#!/usr/bin/env bash
set -euo pipefail

# Persistent state only. Nothing is written to /app.
# /app/organizr/config is a build-time symlink to /config/config.
mkdir -p /config/config /config/db

# Seed the Organizr defaults only where missing. Existing user config is kept.
cp -rn /etc/organizr/config-defaults/. /config/config/

# php-fpm, nginx, pid, socket and temp files live under /tmp.
mkdir -p /tmp/php-sessions
php-fpm8.5 --nodaemonize --fpm-config /etc/organizr/php-fpm.conf &

exec nginx -g 'daemon off;' -c /etc/organizr/nginx.conf
