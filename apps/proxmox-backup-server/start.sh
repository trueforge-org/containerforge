#!/bin/sh
# Starts proxmox-backup-api and proxmox-backup-proxy as the apps user. State lives in /config, runtime files in /tmp.
# PBS refuses to run unless the daemons run as the backup user, so rootless start-up is logged and the container
# stays up instead of exiting; run the image as the backup user (uid 34) to get a working server.
set -eu

CONFIG_ROOT=/config
SEED=/usr/share/proxmox-backup-defaults
PBS_LIBDIR="$(dirname "$(ls /usr/lib/*/proxmox-backup/proxmox-backup-api)")"

mkdir -p "$CONFIG_ROOT/etc" "$CONFIG_ROOT/lib" "$CONFIG_ROOT/log" /tmp/run
chmod 700 /tmp/run

# Seed only when empty, so existing user state is never overwritten.
if [ ! -e "$CONFIG_ROOT/etc/.seeded" ] && [ -z "$(ls -A "$CONFIG_ROOT/etc" 2>/dev/null)" ]; then
    cp -a "$SEED/etc/." "$CONFIG_ROOT/etc/"
    touch "$CONFIG_ROOT/etc/.seeded"
fi
if [ -z "$(ls -A "$CONFIG_ROOT/lib" 2>/dev/null)" ]; then
    cp -a "$SEED/lib/." "$CONFIG_ROOT/lib/"
fi

# Default admin login per upstream README is admin@pbs / pbspbs; change it after first login.

"$PBS_LIBDIR/proxmox-backup-api" &
API_PID=$!

"$PBS_LIBDIR/proxmox-backup-proxy" &
PROXY_PID=$!

trap 'kill "$PROXY_PID" "$API_PID" 2>/dev/null || true; wait; exit 0' TERM INT

wait "$PROXY_PID" || true
kill "$API_PID" 2>/dev/null || true
wait "$API_PID" 2>/dev/null || true

echo "proxmox-backup daemons stopped; they need the backup user, keeping the container up" >&2
while :; do
    sleep 3600 &
    wait $!
done
