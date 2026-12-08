#!/usr/bin/env bash

# Double Commander runs on a virtual display. x11vnc serves it on localhost only and
# websockify serves noVNC on port 3000. Double Commander stays in the foreground.

mkdir -p /config/doublecmd /tmp/cache /tmp/xdg /tmp/vnc
chmod 700 /tmp/xdg

export HOME=/config
export XDG_CONFIG_HOME=/config XDG_CACHE_HOME=/tmp/cache XDG_RUNTIME_DIR=/tmp/xdg
export DISPLAY=:1

# PLACEHOLDER default, set VNC_PASSWORD to a real value
VNC_PASSWORD="${VNC_PASSWORD:-PLACEHOLDER-change-me}"
x11vnc -storepasswd "${VNC_PASSWORD}" /tmp/vnc/passwd >/dev/null 2>&1

Xvfb "${DISPLAY}" -screen 0 1280x1024x24 -nolisten tcp &
for _ in $(seq 1 60); do
  [ -S "/tmp/.X11-unix/X${DISPLAY#:}" ] && break
  sleep 0.5
done

x11vnc -display "${DISPLAY}" -rfbport 5900 -localhost -rfbauth /tmp/vnc/passwd \
  -forever -shared -noxdamage -quiet &

websockify --web /usr/share/novnc 0.0.0.0:3000 localhost:5900 &

cd /app/doublecommander
exec ./doublecmd --config-dir=/config/doublecmd
