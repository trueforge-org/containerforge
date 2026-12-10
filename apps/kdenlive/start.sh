#!/usr/bin/env bash
set -euo pipefail

# Desktop stack: Xvfb display :1, openbox window manager, x11vnc on localhost,
# and websockify serving noVNC on 3001 (the only exposed port).
# Kdenlive runs on the display and is restarted if the user closes it.
# Persistent state goes to /config, scratch and runtime sockets to /tmp.

export DISPLAY=:1
export HOME=/config
export XDG_CONFIG_HOME=/config/.config
export XDG_DATA_HOME=/config/.local/share
export XDG_RUNTIME_DIR=/tmp/runtime-apps
export XDG_CACHE_HOME=/tmp/cache

TITLE="${TITLE:-Kdenlive}"
# Placeholder default so the desktop starts without configuration. Set VNC_PASSWORD to a real value.
VNC_PASSWORD="${VNC_PASSWORD:-placeholder-change-me}"

mkdir -p /config/.config /config/.local/share /tmp/runtime-apps /tmp/cache
chmod 0700 /tmp/runtime-apps

x11vnc -storepasswd "${VNC_PASSWORD}" /tmp/vncpasswd >/dev/null 2>&1
chmod 0600 /tmp/vncpasswd

Xvfb "${DISPLAY}" -screen 0 1920x1080x24 -nolisten tcp -noreset &

for _ in $(seq 1 100); do
    [[ -S /tmp/.X11-unix/X1 ]] && break
    sleep 0.1
done
[[ -S /tmp/.X11-unix/X1 ]] || { echo "kdenlive: Xvfb did not start" >&2; exit 1; }

openbox &

x11vnc -display "${DISPLAY}" -localhost -rfbport 5900 -rfbauth /tmp/vncpasswd \
    -forever -shared -noxdamage -desktop "${TITLE}" &

(
    while true; do
        # kdenlive exits with status 1 without a D-Bus session bus, so run it under dbus-run-session.
        dbus-run-session -- kdenlive || true
        sleep 2
    done
) &

# websockify serves the noVNC web client and proxies WebSocket traffic to x11vnc.
exec websockify --web /usr/share/novnc 3001 localhost:5900
