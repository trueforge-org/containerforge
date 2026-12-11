#!/usr/bin/env bash
set -euo pipefail

export HOME=/config
export XDG_DATA_HOME=/config
export TMPDIR=/tmp

# Verified via the Steam store API: appid 265630 is "Fistful of Frags" (type game,
# is_free true, platforms linux true). The chart's GAME_ID 295230 returned
# success:false from the API, so the confirmed server app ID is 265630.
server_app_id=265630
install_dir=/config/serverfiles
steamcmd_dir=/config/Steam/steamcmd
game_name=fof
game_port=27015

# Seed SteamCMD into /config on first run, the same way the steamcmd base image does.
mkdir -p "${steamcmd_dir}/linux32" "${install_dir}"
if [ ! -f "${steamcmd_dir}/steamcmd.sh" ]; then
    cp /usr/local/share/steamcmd/steamcmd.sh "${steamcmd_dir}/"
    if [ -f /usr/local/share/steamcmd/linux32/steamcmd ]; then
        cp /usr/local/share/steamcmd/linux32/steamcmd "${steamcmd_dir}/linux32/"
    fi
fi

# Install or update the server. Running on every start is idempotent. Writes go only
# to /config and /tmp, never /app.
cd "${steamcmd_dir}"
"${steamcmd_dir}/steamcmd.sh" +force_install_dir "${install_dir}" +login anonymous +app_update "${server_app_id}" validate +quit

# Launch the dedicated server. Source engine dedicated servers use srcds_run, which
# lives in the installed tree. Bind to all interfaces (0.0.0.0) via the default.
cd "${install_dir}"
exec ./srcds_run -game "${game_name}" -console +port "${game_port}"
