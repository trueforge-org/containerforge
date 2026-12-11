#!/usr/bin/env bash

# OrcaSlicer is a GUI application. No display server exists in this image, so run it
# against a headless X server (Xvfb) on a fixed display. Do not write under /app.

export DISPLAY=:99
export HOME=/config
export XDG_CACHE_HOME=/tmp/.cache
export XDG_RUNTIME_DIR=/tmp/runtime-apps
export GDK_BACKEND=x11

mkdir -p /config/.config /tmp/.cache "${XDG_RUNTIME_DIR}" /tmp/.X11-unix
chmod 700 "${XDG_RUNTIME_DIR}"
chmod 1777 /tmp/.X11-unix
rm -f /tmp/.X99-lock

Xvfb "${DISPLAY}" -screen 0 1280x1024x24 -nolisten tcp -ac +extension GLX +render -noreset >/tmp/xvfb.log 2>&1 &

for _ in $(seq 1 50); do
  [ -S /tmp/.X11-unix/X99 ] && break
  sleep 0.2
done
if [ ! -S /tmp/.X11-unix/X99 ]; then
  echo "Xvfb did not start on ${DISPLAY}:"
  cat /tmp/xvfb.log
  exit 1
fi
echo "Xvfb ready on ${DISPLAY}"

cd /config || exit 1
exec /app/orcaslicer/AppRun
