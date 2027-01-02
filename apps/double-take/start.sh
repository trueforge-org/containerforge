#!/usr/bin/env bash
set -euo pipefail

# Replaces upstream entrypoint.sh. Upstream paths /.storage are remapped to /config/storage.
# Not carried over: HA add-on option import (HA_ADDON) and SECRETS_PATH.

store="/config/storage"
mkdir -p "${store}/matches" "${store}/train" "${store}/latest" "${store}/config"

export CONFIG_PATH="${CONFIG_PATH:-${store}/config}"
export SECRETS_PATH="${SECRETS_PATH:-${store}/config}"
export STORAGE_PATH="${STORAGE_PATH:-${store}}"
export MEDIA_PATH="${MEDIA_PATH:-${store}}"

cd /double-take || exit 1

# CPU recognizer. Upstream adds -cnn only when CUDA is detected, which this image does not ship.
/usr/local/bin/recognizer -port 8888 -models /opt/recognizer/models -storage "${store}" -d &

exec node api/server.js
