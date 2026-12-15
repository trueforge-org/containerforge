#!/usr/bin/env bash

# Server files, configs and user-supplied pak files live in /config (fs_homepath).
# Game data is not shipped: copy legitimately owned pak files into /config/baseq3.
mkdir -p /config/baseq3

# Split GAME_PARAMS into words without globbing, so special characters do not break the command.
read -r -a game_params <<< "${GAME_PARAMS:-}"

# The dedicated server binary from the ioquake3 apt package is /usr/lib/ioquake3/ioquake3.
# The server listens on all interfaces by default.
exec /usr/lib/ioquake3/ioquake3 \
    +set fs_homepath /config \
    +set dedicated 2 \
    +set net_port "${Q3_PORT:-27960}" \
    +map "${Q3_MAP:-q3dm0}" \
    "${game_params[@]}"
