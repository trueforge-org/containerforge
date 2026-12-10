#!/usr/bin/env bash

export HOME=/config
export DISPLAY=:0

# QDirStat settings live under $HOME/.config
mkdir -p /config/.config

# virtual X display (fixed size for now)
Xvfb "${DISPLAY}" -screen 0 1280x768x24 -nolisten tcp &
sleep 2

# VNC on 5900 and noVNC on 5800
x11vnc -display "${DISPLAY}" -forever -shared -nopw -listen 0.0.0.0 -rfbport 5900 -quiet &
websockify --web /usr/share/novnc 5800 localhost:5900 &

if [ -n "${QDIRSTAT_STARTUP_SCAN_FOLDER:-}" ]; then
  exec qdirstat "${QDIRSTAT_STARTUP_SCAN_FOLDER}"
fi

# run QDirStat in the foreground so it is the final process
exec qdirstat
