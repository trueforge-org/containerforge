#!/usr/bin/env bash
set -euo pipefail

export HOME=/config
export XDG_DATA_HOME=/config

STEAMCMD_DIR="/config/steamcmd"
SERVER_DIR="/config/serverfiles"
STEAMCMD_TMP_DIR="/tmp/steamcmd"
# UNVERIFIED: Steam dedicated server app ID (taken from the TrueCharts chart).
GAME_ID="1963720"
# UNVERIFIED: server binary name and launch flags. Confirm from the installed files.
SERVER_BIN="${SERVER_DIR}/CoreKeeperServer"

STEAM_LOGIN_USER="${STEAM_USERNAME:-anonymous}"
STEAM_LOGIN_PASSWORD="${STEAM_PASSWORD:-}"
VALIDATE="${VALIDATE:-false}"

mkdir -p "${STEAMCMD_DIR}" "${SERVER_DIR}" "${STEAMCMD_TMP_DIR}"

# SteamCMD must run from a writable directory because it updates itself.
if [ ! -f "${STEAMCMD_DIR}/steamcmd.sh" ]; then
    if [ -f /usr/local/share/steamcmd/steamcmd.sh ]; then
        cp /usr/local/share/steamcmd/steamcmd.sh "${STEAMCMD_DIR}/"
    else
        echo "Error: steamcmd.sh not found in /usr/local/share/steamcmd." >&2
        exit 1
    fi
fi

if [ "$#" -gt 0 ]; then
    exec "$@"
fi

if [ "${STEAM_LOGIN_USER}" != "anonymous" ] && [ -z "${STEAM_LOGIN_PASSWORD}" ]; then
    echo "Error: STEAM_PASSWORD is required when using authenticated Steam login." >&2
    exit 1
fi

escape_steam_arg() {
    local value="$1"
    value="${value//\\/\\\\}"
    value="${value//\"/\\\"}"
    printf '%s' "${value}"
}

run_steamcmd_script() {
    local script_file status=0
    script_file="$(mktemp "${STEAMCMD_TMP_DIR}/steamcmd-script.XXXXXX")"
    chmod 600 "${script_file}"

    {
        echo "@ShutdownOnFailedCommand 1"
        echo "force_install_dir \"$(escape_steam_arg "${SERVER_DIR}")\""
        if [ "${STEAM_LOGIN_USER}" = "anonymous" ]; then
            echo "login anonymous"
        else
            echo "login \"$(escape_steam_arg "${STEAM_LOGIN_USER}")\" \"$(escape_steam_arg "${STEAM_LOGIN_PASSWORD}")\""
        fi
        for cmd in "$@"; do
            echo "${cmd}"
        done
        echo "quit"
    } > "${script_file}"

    "${STEAMCMD_DIR}/steamcmd.sh" +runscript "${script_file}" || status=$?
    rm -f "${script_file}"
    return "${status}"
}

APP_UPDATE_CMD="app_update ${GAME_ID}"
if [ "${VALIDATE}" = "true" ]; then
    APP_UPDATE_CMD="${APP_UPDATE_CMD} validate"
fi

# The first app_update right after the SteamCMD self-update can fail with "Missing configuration", so retry.
installed=false
for attempt in 1 2 3; do
    if run_steamcmd_script "${APP_UPDATE_CMD}"; then
        installed=true
        break
    fi
    echo "SteamCMD attempt ${attempt}/3 failed for app ${GAME_ID}." >&2
    sleep 5
done

if [ "${installed}" != "true" ]; then
    echo "Error: SteamCMD failed to install or update app ${GAME_ID}. Check the output above." >&2
fi

# Without an installed server there is nothing to run. Stay up (idle) so the container can be restarted
# later with access to Steam, instead of crash-looping.
if [ ! -x "${SERVER_BIN}" ]; then
    echo "Server is not installed, idling. Restart the container with access to Steam to download it." >&2
    exec sleep infinity
fi

cd "${SERVER_DIR}"
exec "${SERVER_BIN}" -batchmode
