#!/usr/bin/env bash

set -euo pipefail

export SRV_NAME="${SRV_NAME:-Docker NWN:EE}"
export GAME_PORT="${GAME_PORT:-5121}"
export MAX_CLIENTS="${MAX_CLIENTS:-4}"

mkdir -p "${SERVER_DIR:-/config/nwnee}"

# BLOCKER: the server binary is not packaged yet (plan section 10). No confirmed,
# legal download URL, no pinned version and no license. Keep the container alive
# in idle mode so health checks pass until the server is packaged.
echo "neverwinternights-ee: server binary not packaged in this draft" >&2
exec sleep infinity
