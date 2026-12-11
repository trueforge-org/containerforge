#!/usr/bin/env bash
set -eu

HTTP_PORT="${HTTP_PORT:-8080}"

# writable state lives in /config (may be empty); scratch goes to /tmp
mkdir -p /config/cache /config/bridges /config/formats /tmp/nginx /tmp/sessions
[[ -f /config/whitelist.txt ]] || touch /config/whitelist.txt

sed "s/__HTTP_PORT__/${HTTP_PORT}/" /etc/nginx/rss-bridge.conf.template > /tmp/nginx/nginx.conf

env -u LD_PRELOAD nginx -c /tmp/nginx/nginx.conf -g "daemon off;" &

# curl-impersonate is preloaded for php-fpm only: the curl CLI used by the healthcheck breaks with it
export LD_PRELOAD=/usr/local/lib/curl-impersonate/libcurl-impersonate.so
exec php-fpm8.5 --nodaemonize --fpm-config /etc/php/8.5/fpm/php-fpm.conf
