#!/bin/sh
set -eu

# Sourcegraph upstream image (docker.io/sourcegraph/server) is root-oriented and
# amd64 only. It bundles postgres, redis, nginx and the frontend, starts its own
# internal services via /sbin/tini -- /server, and binds port 7080.
#
# The server writes config to /etc/sourcegraph and application data to
# /var/opt/sourcegraph. /config is empty at first start (fresh volume), so create
# the writable copies under /config. The image builds /etc/sourcegraph,
# /var/opt/sourcegraph, /var/run, /var/lib/nginx/tmp, /root/site-config.json,
# /var/lib/prometheus, /var/log and /var/cache as symlinks into /config, so the
# server persists state on /config and survives an empty-/config first start.
mkdir -p /config/etc/sourcegraph /config/var/opt/sourcegraph /config/var/run \
    /config/var/lib/nginx/tmp /config/var/lib/prometheus/data /config/var/log \
    /config/var/cache /config/var/opt/sourcegraph/prometheus

# Wait for postgres to accept connections before /server starts its migrator,
# which needs a ready database.
for i in $(seq 1 60); do
    if pg_isready -h 127.0.0.1 -p 5432 >/dev/null 2>&1; then
        break
    fi
    sleep 1
done

exec /server
