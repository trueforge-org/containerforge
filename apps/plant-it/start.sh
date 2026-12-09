#!/usr/bin/env bash

mkdir -p /config/uploads /config/certificates /tmp/nginx

# client web server, daemonised; pid and temp paths are under /tmp (read-only rootfs)
nginx -c /etc/nginx/nginx.conf

cd /app/plant-it || exit 1

export MYSQL_HOST="${MYSQL_HOST:-mariadb}"
export MYSQL_PORT="${MYSQL_PORT:-3306}"
export MYSQL_DATABASE="${MYSQL_DATABASE:-plantit}"
export MYSQL_USERNAME="${MYSQL_USERNAME:-plantit}"
export MYSQL_PSW="${MYSQL_PSW:-placeholder-change-me}"
export CACHE_HOST="${CACHE_HOST:-valkey}"
export CACHE_PORT="${CACHE_PORT:-6379}"
export JWT_SECRET="${JWT_SECRET:-placeholder-change-me-jwt-secret}"
export UPLOAD_DIR="${UPLOAD_DIR:-/config/uploads}"
export CERTIFICATE_DIR="${CERTIFICATE_DIR:-/config/certificates}"

exec java -Djava.io.tmpdir=/tmp -jar /app/plant-it/backend/app.jar
