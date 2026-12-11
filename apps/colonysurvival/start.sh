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
UPDATE_ARGS=(+force_install_dir "${SERVER_DIR}" +login anonymous)
if [ "${STEAM_APP_VALIDATE:-false}" = "true" ]; then
    UPDATE_ARGS+=(+app_update "${STEAM_APP_ID}" validate)
else
    UPDATE_ARGS+=(+app_update "${STEAM_APP_ID}")
fi
UPDATE_ARGS+=(+quit)

# Retry: the first app_update right after the steamcmd self-update can fail,
# and Steam may be unreachable at container start.
for attempt in 1 2 3; do
    if "${STEAMCMD_DIR}/steamcmd.sh" "${UPDATE_ARGS[@]}"; then
        break
    fi
    echo "steamcmd failed (attempt ${attempt}/3), retrying in 5s..." >&2
    sleep 5
done

cd "${SERVER_DIR}"

# The server binary name is not confirmed from a fetched source; check for the
# installed app marker, then try the known executable name. If neither is
# available, idle so the container stays up and can be retried with Steam access.
if [ -f steam_appid.txt ] && [ -x ./colonyserver.x86_64 ]; then
    exec ./colonyserver.x86_64 +server.gameport 27016
fi

echo "Server is not installed, idling. Restart the container with access to Steam to download it." >&2
exec sleep infinity
