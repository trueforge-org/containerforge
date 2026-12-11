#!/usr/bin/env bash
set -euo pipefail

export STEAM_APP_IDS="${STEAM_APP_IDS:-1502300}"
export STEAM_INSTALL_DIR="${STEAM_INSTALL_DIR:-/config/serverfiles}"
export STEAM_APP_VALIDATE="${STEAM_APP_VALIDATE:-false}"

# The base start script copies only steamcmd.sh when it is missing, and this image has no
# linux32/steamcmd to copy, so seed both files from the Ubuntu package when they are missing.
mkdir -p /config/Steam/steamcmd/linux32
[ -f /config/Steam/steamcmd/steamcmd.sh ] || cp /usr/lib/games/steam/steamcmd.sh /config/Steam/steamcmd/
[ -f /config/Steam/steamcmd/linux32/steamcmd ] || cp /usr/lib/games/steam/steamcmd /config/Steam/steamcmd/linux32/

# Install or update the app through the base start script. "+quit" makes the base run its
# app_update loop and then quit SteamCMD, instead of opening an interactive shell.
/start.sh +quit

SERVER_BIN="${STEAM_INSTALL_DIR}/Server_Linux_x64"
if [ ! -x "${SERVER_BIN}" ]; then
    echo "Error: server binary not found after install: ${SERVER_BIN}" >&2
    exit 1
fi

# Run the Unity dedicated server in batch mode with its log on stdout. It logs
# "[ServerStartupStatus] ... State: Ready" when it is serving.
cd "${STEAM_INSTALL_DIR}"
exec "${SERVER_BIN}" -batchmode -nographics -logFile -
