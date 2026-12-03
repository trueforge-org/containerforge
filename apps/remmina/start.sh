#!/usr/bin/env bash

# Create state directories only. Nothing is seeded, and nothing is written under /app.
mkdir -p /config/xdg/remmina /tmp/cache /tmp/runtime
chmod 0700 /tmp/runtime

# Display fallback: keep a DISPLAY the caller provides, otherwise start Xvfb on :99.
if [ -z "${DISPLAY:-}" ]; then
  export DISPLAY=:99
  Xvfb "${DISPLAY}" -screen 0 1280x1024x24 -nolisten tcp >/tmp/xvfb.log 2>&1 &
  for _ in $(seq 1 50); do
    [ -S "/tmp/.X11-unix/X${DISPLAY#:}" ] && break
    sleep 0.2
  done
fi

exec remmina
