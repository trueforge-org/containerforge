#!/usr/bin/env bash
# FreeTube wrapper for ContainerForge. The web desktop itself is the kasmvnc start script,
# which is not re-implemented here.
set -euo pipefail

# create directory structure
# the kasmvnc start script seeds /defaults/autostart into ${XDG_CONFIG_HOME}/openbox
mkdir -p \
    /config/.config \
    /tmp/.cache

exec /usr/local/bin/kasmvnc-start.sh "$@"
