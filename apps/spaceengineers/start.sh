#!/usr/bin/env bash
set -euo pipefail

: "${INSTANCE_NAME:=SpaceEngineers}"
export WINEPREFIX="${WINEPREFIX:-/config/wineprefix}"
GAME_DIR=/config/SpaceEngineersDedicated
INSTANCE_DIR="/config/instances/${INSTANCE_NAME}"

mkdir -p "${GAME_DIR}" /config/instances /config/plugins "${INSTANCE_DIR}"

# Install or update the dedicated server (Steam app 298740) with anonymous login. Several GB on first start.
# The first run after the steamcmd self-update can fail with "Missing configuration", so retry.
STEAMCMD_ARGS="${STEAMCMD_ARGS:-validate}"
for attempt in 1 2 3; do
  if steamcmd +@sSteamCmdForcePlatformType windows +force_install_dir "${GAME_DIR}" \
    +login anonymous +app_update 298740 ${STEAMCMD_ARGS} +quit; then
    break
  fi
  echo "steamcmd failed (attempt ${attempt}/3), continuing with any existing install if all attempts fail" >&2
  sleep 5
done

if [[ ! -x "${GAME_DIR}/DedicatedServer64/SpaceEngineersDedicated.exe" ]]; then
  echo "Server is not installed, idling. Restart the container with access to Steam to download it." >&2
  exec sleep infinity
fi

# Create the Wine prefix once.
if [[ ! -f "${WINEPREFIX}/.initialised" ]]; then
  xvfb-run -a wineboot --init
  touch "${WINEPREFIX}/.initialised"
fi

# Plugins: copy from /config/plugins into the game dir on each start.
if compgen -G "/config/plugins/*" >/dev/null; then
  mkdir -p "${GAME_DIR}/Plugins"
  cp -a /config/plugins/. "${GAME_DIR}/Plugins/"
fi

PUBLIC_IP="${PUBLIC_IP:-}"

cd "${GAME_DIR}/DedicatedServer64"
if ! wine SpaceEngineersDedicated.exe \
    -noconsole -ignorelastsession -path "Z:\\config\\instances\\${INSTANCE_NAME}"; then
  echo "Server failed to start, idling. Restart the container with a working Wine display to run the server." >&2
  exec sleep infinity
fi
