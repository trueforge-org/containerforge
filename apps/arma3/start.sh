#!/usr/bin/env bash
set -euo pipefail

export HOME=/config
export XDG_DATA_HOME=/config

ARMA_DIR="/config/arma3"
mkdir -p "${ARMA_DIR}"

# Seed a minimal server.cfg only when missing. Never overwrite user state.
if [ ! -f "${ARMA_DIR}/server.cfg" ]; then
    cp /defaults/server.cfg "${ARMA_DIR}/server.cfg"
fi

# Install or update the server. Call steamcmd directly: /usr/local/bin/steamcmd
# runs /start.sh, which is this script, so it must not be used here.
STEAM_UPDATE_ARGS=()
if [ "${VALIDATE:-false}" = "true" ]; then
    STEAM_UPDATE_ARGS=(validate)
fi
# The first run after the steamcmd self-update can fail with "Missing configuration", so retry.
for attempt in 1 2 3; do
    if /usr/local/share/steamcmd/steamcmd.sh +force_install_dir "${ARMA_DIR}" +login anonymous +app_update 233780 "${STEAM_UPDATE_ARGS[@]}" +quit; then
        break
    fi
    echo "steamcmd failed (attempt ${attempt}/3), continuing with any existing install if all attempts fail" >&2
    sleep 5
done

cd "${ARMA_DIR}"
if [ ! -x "./arma3server_x64" ]; then
    echo "Server is not installed, idling. Restart the container with access to Steam to download it." >&2
    exec sleep infinity
fi
# UNVERIFIED: server binary name (arma3server_x64 is a guess) and Linux launch arguments.
# The chart passes -config=server.cfg and an empty -mod=.
# UNVERIFIED: the server must bind all interfaces; test from outside the container.
exec ./arma3server_x64 -config=server.cfg -port=2302
