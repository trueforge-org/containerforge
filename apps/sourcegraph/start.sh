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
    /config/var/cache /config/var/opt/sourcegraph/prometheus /config/alertmanager

exec /server
