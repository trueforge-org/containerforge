#!/usr/bin/env bash
set -eu

CONF=/config/data/conf
DATA=/config/data
RUN=/tmp/backuppc-run

mkdir -p "${CONF}" /config/etc /config/home "${DATA}/pc" "${DATA}/pool" "${DATA}/cpool" "${DATA}/log" "${DATA}/trash" "${RUN}"

# Seed defaults only when missing. Existing user files are never overwritten.
if [ ! -f "${CONF}/config.pl" ]; then
  cp /app/backuppc/conf/config.pl "${CONF}/config.pl"
fi
if [ ! -f "${CONF}/hosts" ]; then
  cp /app/backuppc/conf/hosts "${CONF}/hosts"
fi

# Web login for the BackupPC admin UI. The default password is a PLACEHOLDER.
# Change it with BACKUPPC_WEB_PASSWORD before exposing the port.
if [ ! -s /config/etc/htpasswd ]; then
  WEB_USER="${BACKUPPC_WEB_USER:-backuppc}"
  WEB_PASSWORD="${BACKUPPC_WEB_PASSWORD:-PLACEHOLDER-change-me}"
  printf '%s:%s\n' "${WEB_USER}" "$(openssl passwd -6 "${WEB_PASSWORD}")" > /config/etc/htpasswd
fi

exec /usr/bin/supervisord -c /etc/supervisord.conf
