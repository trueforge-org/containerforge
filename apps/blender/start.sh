#!/usr/bin/env bash

set -eu

mkdir -p /config/blender
cd /config/blender

export DISPLAY=:99
Xvfb :99 -screen 0 1920x1080x24 -nolisten tcp &

# Wait for the X server socket before attaching the VNC server to it.
for _ in $(seq 100); do
    [ -S /tmp/.X11-unix/X99 ] && break
    sleep 0.1
done

# Web viewer on 3001. x11vnc serves the display on localhost only, with a placeholder
# password (VNC_PASSWORD), and websockify serves the noVNC client and proxies it to x11vnc.
/usr/bin/x11vnc -storepasswd "${VNC_PASSWORD:-changeme}" /tmp/vnc.passwd >/dev/null 2>&1
/usr/bin/x11vnc -display :99 -rfbport 5900 -localhost -rfbauth /tmp/vnc.passwd -forever -shared -quiet &
/usr/bin/websockify --web /usr/share/novnc 3001 127.0.0.1:5900 &
echo "noVNC web viewer listening on 3001"

exec /usr/bin/blender
