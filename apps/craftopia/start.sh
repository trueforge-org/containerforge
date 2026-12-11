#!/usr/bin/env bash
set -euo pipefail

# Craftopia dedicated server (Steam app 1670340), installed with SteamCMD into /config.
# Install and update are implemented. The launch step is blocked: the server binary
# and its arguments are UNVERIFIED, so this script refuses to start a guessed binary.

export HOME=/config
export XDG_DATA_HOME=/config
export TMPDIR=/tmp

APP_ID=1670340
STEAMCMD_DIR=/config/Steam/steamcmd
SERVER_DIR=/config/serverfiles
STEAM_APP_VALIDATE="${STEAM_APP_VALIDATE:-false}"

mkdir -p "${SERVER_DIR}" /tmp/steam

# Seed the SteamCMD bootstrap only when it is missing (same approach as apps/steamcmd).
if [ ! -f "${STEAMCMD_DIR}/steamcmd.sh" ]; then
    if [ ! -f /usr/local/share/steamcmd/steamcmd.sh ]; then
        echo "Error: SteamCMD bootstrap not found in /usr/local/share/steamcmd." >&2
        exit 1
    fi
    mkdir -p "${STEAMCMD_DIR}/linux32"
    cp /usr/local/share/steamcmd/steamcmd.sh "${STEAMCMD_DIR}/"
    if [ -f /usr/local/share/steamcmd/linux32/steamcmd ]; then
        cp /usr/local/share/steamcmd/linux32/steamcmd "${STEAMCMD_DIR}/linux32/"
    fi
fi

# Install or update the server idempotently. Anonymous login only in this draft.
SCRIPT_FILE="$(mktemp /tmp/steamcmd-script.XXXXXX)"
{
    echo "@ShutdownOnFailedCommand 1"
    echo "login anonymous"
    echo "force_install_dir ${SERVER_DIR}"
    if [ "${STEAM_APP_VALIDATE}" = "true" ]; then
        echo "app_update ${APP_ID} validate"
    else
        echo "app_update ${APP_ID}"
    fi
    echo "quit"
} > "${SCRIPT_FILE}"

# SteamCMD can fail on the first run right after its self-update ("Missing configuration"),
# and it cannot reach Steam in every network. Retry, then continue without failing the container.
installed=0
for attempt in 1 2 3; do
    if "${STEAMCMD_DIR}/steamcmd.sh" +runscript "${SCRIPT_FILE}"; then
        installed=1
        break
    fi
    echo "Warning: SteamCMD failed to install or update app ${APP_ID} (attempt ${attempt}/3)." >&2
    sleep 5
done
rm -f "${SCRIPT_FILE}"
if [ "${installed}" -ne 1 ]; then
    echo "Warning: app ${APP_ID} was not installed or updated. Continuing with any existing files in ${SERVER_DIR}." >&2
fi

# The Craftopia server binary and its arguments are not verified yet, so the server is not launched.
# Stay up instead of exiting, so the container keeps running until the launch step is confirmed.
echo "Warning: the Craftopia launch command is not verified yet, so the server is not started. Files are in ${SERVER_DIR}. Idling." >&2
exec sleep infinity
