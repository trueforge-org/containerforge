#!/usr/bin/env bash
set -euo pipefail

GAME_APP_ID=1829350 # Steam app id of the V Rising dedicated server (default branch)
DATA_DIR=/config/vrising
SERVER_DIR="${DATA_DIR}/server"
# SteamCMD re-execs itself from below its state dir, so it must live on an
# exec-capable filesystem. /tmp is noexec under forgetool's plain --tmpfs /tmp,
# so SteamCMD state lives in /config (a mounted RW volume) instead.
STEAM_HOME=/config/steam

export HOME=/config
export WINEPREFIX=/config/wine
export WINEDEBUG=-all

mkdir -p "${DATA_DIR}/Settings" "${DATA_DIR}/Saves" "${SERVER_DIR}" "${STEAM_HOME}"

# Install or update the server. The first start downloads several GB from Steam,
# which CI cannot reach, so retry transient failures and fall back to idling
# when Steam is unreachable instead of crashing the container.
for attempt in 1 2 3; do
  if HOME="${STEAM_HOME}" /usr/games/steamcmd \
    +force_install_dir "${SERVER_DIR}" \
    +login anonymous \
    +app_update "${GAME_APP_ID}" \
    +quit; then
    break
  fi
  echo "steamcmd failed (attempt ${attempt}/3), continuing with any existing install" >&2
  sleep 5
done

if [[ ! -f "${SERVER_DIR}/VRisingServer.exe" ]]; then
  echo "Server is not installed, idling. Restart the container with access to Steam to download it." >&2
  exec sleep infinity
fi

cd "${SERVER_DIR}"
exec xvfb-run -a wine64 "${SERVER_DIR}/VRisingServer.exe" \
  -persistentDataPath "${DATA_DIR}" \
  -saveName "${SAVE_NAME:-world1}" \
  -gamePort "${GAME_PORT:-27015}" \
  -queryPort "${QUERY_PORT:-27016}"
