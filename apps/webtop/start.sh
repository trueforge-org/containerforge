#!/usr/bin/env bash
set -euo pipefail

export HOME=/config
export DISPLAY=:1
export XDG_RUNTIME_DIR=/tmp/runtime-apps
export XDG_CACHE_HOME=/tmp/cache
TITLE="${TITLE:-Ubuntu Openbox}"

# /tmp is the only writable scratch space (read-only rootfs), so the X socket dir and runtime dirs live there.
mkdir -p /config /tmp/.X11-unix /tmp/cache
chmod 1777 /tmp/.X11-unix
mkdir -p "${XDG_RUNTIME_DIR}"
chmod 0700 "${XDG_RUNTIME_DIR}"

# Virtual X display
Xvfb "${DISPLAY}" -screen 0 1280x800x24 -nolisten tcp &
for _ in $(seq 1 30); do
  [[ -S "/tmp/.X11-unix/X${DISPLAY#:}" ]] && break
  sleep 1
done

cd /config
xsetroot -name "${TITLE}" || true
openbox --sm-disable &

# VNC server bound to localhost; only websockify (below) connects to it.
x11vnc -display "${DISPLAY}" -localhost -rfbport 5900 -forever -shared -nopw -quiet &

# websockify serves the noVNC web client on 0.0.0.0:3000 and proxies WebSocket traffic to VNC.
exec websockify --web /usr/share/novnc 3000 localhost:5900
