#!/usr/bin/env bash
set -euo pipefail

# All state lives in /config (WORKDIR), so the default ./config.yml and ./data paths land on the volume.
mkdir -p /config
cd /config

# TOKEN is read from the environment by zurg; it is never passed on the command line.
# On first run zurg writes a default /config/config.yml and exits 0 until a Real-Debrid token is set.
# Without a token, stay up in a setup state instead of exiting, so the container can be configured.
trap 'exit 0' TERM INT

set +e
/app/zurg/zurg --config /config/config.yml
rc=$?
set -e

if [ "${rc}" -eq 0 ] && [ -z "${TOKEN:-}" ]; then
  echo "zurg setup: no Real-Debrid token set. Put it in /config/config.yml or set TOKEN, then restart the container."
  while true; do
    sleep 3600 &
    wait $!
  done
fi

exit "${rc}"
