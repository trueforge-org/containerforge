#!/usr/bin/env bash

set -euo pipefail

mkdir -p /config/kerio /tmp/run

# Seed the data folder from the packaged template only when it is empty; never overwrite the store.
if [ -z "$(ls -A /config/kerio 2>/dev/null)" ]; then
  cp -a /usr/share/kerio-connect-dist/. /config/kerio/
fi

cd /opt/kerio/mailserver

# The daemon forks into the background and the launcher exits, so keep this script alive
# while it runs and forward stop signals to it.
./mailserver /opt/kerio/mailserver

# shellcheck disable=SC2329
stop() {
  pkill -TERM -x mailserver || true
  for _ in $(seq 1 60); do
    pgrep -x mailserver >/dev/null || break
    sleep 1
  done
  exit 0
}
trap stop TERM INT

log=/opt/kerio/mailserver/store/logs/debug.log
for _ in $(seq 1 30); do
  [ -f "$log" ] && break
  sleep 1
done
[ -f "$log" ] && tail -n +1 -F "$log" &

while pgrep -x mailserver >/dev/null; do
  sleep 2 &
  wait $!
done
echo "mailserver exited" >&2
exit 1
