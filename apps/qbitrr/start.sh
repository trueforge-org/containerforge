#!/bin/bash
set -euo pipefail

QBITRR_OVERRIDES_DATA_PATH="${QBITRR_OVERRIDES_DATA_PATH:-/config}"

if [[ "${1:-}" == "/start.sh" ]]; then
  shift
fi

# Persistent state lives in /config. qBitrr writes its own config.toml on first start,
# then exits and asks the user to edit it. Generate it once, then seed labelled placeholders
# so the container starts on its own. Existing config files are never touched.
mkdir -p "$QBITRR_OVERRIDES_DATA_PATH"
export QBITRR_OVERRIDES_DATA_PATH

CONFIG_FILE="$QBITRR_OVERRIDES_DATA_PATH/config.toml"
if [[ ! -f "$CONFIG_FILE" ]]; then
  # The first run only generates config.toml and exits with status 0, so its exit status is ignored.
  /app/venv/bin/python -m qBitrr.main || true
  # PLACEHOLDER values for qBittorrent and Arr endpoints. Replace them in config.toml with real settings.
  sed -i 's/"CHANGE_ME"/"PLACEHOLDER"/g' "$CONFIG_FILE"
fi

# Scratch space goes to /tmp, since /app is read-only at runtime.
export TMPDIR=/tmp

# UNVERIFIED: the web UI must listen on 0.0.0.0:6969 for other containers. Check the default bind address in qBitrr's config.
exec /app/venv/bin/python -m qBitrr.main "$@"
