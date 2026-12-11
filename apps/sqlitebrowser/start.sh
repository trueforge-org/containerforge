#!/usr/bin/env bash

# Create state directories only. Nothing is seeded, and nothing is written under /app.
mkdir -p /config/xdg /tmp/cache /tmp/runtime /tmp/.X11-unix
chmod 0700 /tmp/runtime

export DISPLAY=:99

# Virtual X display for the Qt GUI. Its log goes to /tmp.
Xvfb "${DISPLAY}" -screen 0 1280x1024x24 -nolisten tcp >/tmp/xvfb.log 2>&1 &

# Wait for the X socket before starting the app.
for _ in $(seq 1 50); do
  [ -S "/tmp/.X11-unix/X${DISPLAY#:}" ] && break
  sleep 0.2
done
if [ ! -S "/tmp/.X11-unix/X${DISPLAY#:}" ]; then
  echo "Xvfb did not create its socket, see /tmp/xvfb.log" >&2
  exit 1
fi

exec sqlitebrowser
