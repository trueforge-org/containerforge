#!/usr/bin/env bash
set -euo pipefail

export HOME=/config
export XDG_DATA_HOME=/config

# Longvinter Dedicated Server (Steam app 1639880, anonymous login).
APP_ID=1639880
STEAMCMD_DIR=/config/Steam/steamcmd
SERVER_DIR=/config/serverfiles
CONFIG_DIR="${SERVER_DIR}/Longvinter/Saved/Config/LinuxServer"
GAME_PORT="${GAME_PORT:-27016}"

if ! [[ "${GAME_PORT}" =~ ^[0-9]+$ ]]; then
    echo "Error: GAME_PORT must be numeric." >&2
    exit 1
fi

mkdir -p "${SERVER_DIR}" "${STEAMCMD_DIR}/linux32" /tmp/steam

# Seed SteamCMD into /config only when it is missing (same approach as apps/steamcmd/start.sh).
if [ ! -f "${STEAMCMD_DIR}/steamcmd.sh" ]; then
    if [ -f /usr/local/share/steamcmd/steamcmd.sh ]; then
        cp -L /usr/local/share/steamcmd/steamcmd.sh "${STEAMCMD_DIR}/steamcmd.sh"
        if [ -f /usr/local/share/steamcmd/linux32/steamcmd ]; then
            cp /usr/local/share/steamcmd/linux32/steamcmd "${STEAMCMD_DIR}/linux32/"
        fi
    else
        echo "Error: steamcmd.sh not found in /usr/local/share/steamcmd." >&2
        exit 1
    fi
fi

INSTALL_CMD=(+app_update "${APP_ID}")
if [ "${STEAM_APP_VALIDATE:-false}" = "true" ]; then
    INSTALL_CMD+=(validate)
fi

echo "---Installing or updating Longvinter dedicated server---"
cd "${STEAMCMD_DIR}"
"${STEAMCMD_DIR}/steamcmd.sh" +force_install_dir "${SERVER_DIR}" +login anonymous "${INSTALL_CMD[@]}" +quit

# The server loads the Steam API library from ~/.steam/sdk64.
if [ ! -f /config/.steam/sdk64/steamclient.so ] && [ -d "${STEAMCMD_DIR}/linux64" ]; then
    mkdir -p /config/.steam/sdk64
    cp -R "${STEAMCMD_DIR}/linux64/." /config/.steam/sdk64/
fi

# Strip newlines so env values cannot inject extra ini keys.
clean() {
    printf '%s' "${1//[$'\r\n']/ }"
}

# Seed the server config only when missing. Never overwrite existing user state.
mkdir -p "${CONFIG_DIR}"
if [ ! -f "${CONFIG_DIR}/Game.ini" ]; then
    echo "---No Game.ini found, creating it---"
    {
        echo "[/Game/Blueprints/Server/GI_AdvancedSessions.GI_AdvancedSessions_C]"
        echo "ServerName=$(clean "${SERVER_NAME:-Longvinter}")"
        echo "MaxPlayers=$(clean "${MAX_PLAYERS:-32}")"
        echo "ServerMOTD=$(clean "${SERVER_MOTD:-}")"
        echo "Password=$(clean "${SERVER_PASSWORD:-}")"
        echo "CommunityWebsite="
        echo ""
        echo "[/Game/Blueprints/Server/GM_Longvinter.GM_Longvinter_C]"
        echo "AdminSteamID=$(clean "${ADMIN_STEAM_ID:-}")"
    } > "${CONFIG_DIR}/Game.ini"
    chmod 600 "${CONFIG_DIR}/Game.ini"
fi

SERVER_BIN="${SERVER_DIR}/Longvinter/Binaries/Linux/LongvinterServer-Linux-Shipping"
if [ ! -f "${SERVER_BIN}" ]; then
    echo "Error: ${SERVER_BIN} not found after the SteamCMD install." >&2
    exit 1
fi
chmod +x "${SERVER_BIN}"

echo "---Start Server---"
cd "${SERVER_DIR}"
# GAME_PARAMS is intentionally word-split into extra server arguments.
# shellcheck disable=SC2086
exec "${SERVER_BIN}" Longvinter -Port="${GAME_PORT}" -log ${GAME_PARAMS:-}
