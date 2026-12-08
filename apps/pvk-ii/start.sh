#!/usr/bin/env bash
set -euo pipefail

export HOME=/config

STEAM_APP_ID=17575
SERVER_DIR=/config/serverfiles
STEAM_DIR=/config/steamcmd
STEAM_BIN=/config/Steam/steamcmd/steamcmd.sh

mkdir -p "${SERVER_DIR}" "${STEAM_DIR}" /config/Steam/steamcmd/linux32

# Bootstrap SteamCMD into /config, as apps/steamcmd does.
if [ ! -f "${STEAM_BIN}" ]; then
    cp /usr/local/share/steamcmd/steamcmd.sh "${STEAM_BIN}"
    if [ -f /usr/local/share/steamcmd/linux32/steamcmd ]; then
        cp /usr/local/share/steamcmd/linux32/steamcmd /config/Steam/steamcmd/linux32/
    fi
fi

# Install or update the server. Validate only when requested.
update_args=(+force_install_dir "${SERVER_DIR}" +login anonymous +app_update "${STEAM_APP_ID}")
if [ "${STEAM_APP_VALIDATE:-false}" = "true" ]; then
    update_args+=(validate)
fi
cd "${STEAM_DIR}"

# SteamCMD often fails its first run with "Missing configuration" while it self-updates, so retry.
installed=false
for attempt in 1 2 3; do
    if "${STEAM_BIN}" "${update_args[@]}" +quit && [ -x "${SERVER_DIR}/srcds_run" ]; then
        installed=true
        break
    fi
    echo "SteamCMD install attempt ${attempt} of 3 did not finish the server install." >&2
    sleep 5
done

if [ "${installed}" != "true" ]; then
    echo "Could not install Steam app ${STEAM_APP_ID}; keeping the container up so the cause can be inspected. Restart the container to retry." >&2
    exec sleep infinity
fi

# Split GAME_PARAMS on whitespace without eval, so env values are never run as shell code.
read -r -a game_params <<< "${GAME_PARAMS:--maxplayers 18 +map bt_island}"

cd "${SERVER_DIR}"
exec ./srcds_run -game pvkii "${game_params[@]}" -console +port "${GAME_PORT:-27015}"
