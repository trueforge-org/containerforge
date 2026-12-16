#!/usr/bin/env bash
set -euo pipefail

export HOME=/config
export XDG_CACHE_HOME=/tmp
export TMPDIR=/tmp

STEAM_APP_ID=748090
STEAMCMD_DIR="/config/Steam/steamcmd"
SERVER_DIR="/config/serverfiles"

mkdir -p "${STEAMCMD_DIR}/linux32" "${SERVER_DIR}" /tmp/steam

# Seed the writable SteamCMD copy only when it is missing (it self-updates in place).
if [ ! -f "${STEAMCMD_DIR}/steamcmd.sh" ]; then
    if [ ! -f /usr/local/share/steamcmd/steamcmd.sh ]; then
        echo "Error: steamcmd.sh not found in the image." >&2
        exit 1
    fi
    cp /usr/local/share/steamcmd/steamcmd.sh "${STEAMCMD_DIR}/"
    if [ -f /usr/local/share/steamcmd/linux32/steamcmd ]; then
        cp /usr/local/share/steamcmd/linux32/steamcmd "${STEAMCMD_DIR}/linux32/"
    fi
fi

# Install or update the server. Anonymous login only: no password is passed.
# Retry transient Steam failures, then idle if Steam is unreachable (game servers
# download gigabytes from Steam at first start, which CI cannot do).
for attempt in 1 2 3; do
    if "${STEAMCMD_DIR}/steamcmd.sh" +force_install_dir "${SERVER_DIR}" +login anonymous +app_update "${STEAM_APP_ID}" +quit; then
        break
    fi
    echo "steamcmd failed (attempt ${attempt}/3), continuing with any existing install" >&2
    sleep 5
done

if [ ! -f "${SERVER_DIR}/colonyserver.x86_64" ]; then
    echo "Server is not installed, idling. Restart the container with access to Steam to download it." >&2
    exec sleep infinity
fi

cd "${SERVER_DIR}"
exec ./colonyserver.x86_64 +server.gameport 27016
