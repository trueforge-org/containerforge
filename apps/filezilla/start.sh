#!/usr/bin/env bash

# UNVERIFIED: the display stack (Xvfb plus a remote desktop) is not chosen yet; it must start before filezilla.
mkdir -p /config/filezilla /tmp/cache

export HOME=/config
export XDG_CONFIG_HOME=/config
export XDG_CACHE_HOME=/tmp/cache

# GTK needs a display. Start a virtual one when none is set.
if [ -z "${DISPLAY:-}" ]; then
  export DISPLAY=:99
  Xvfb "$DISPLAY" -screen 0 1280x1024x24 -nolisten tcp >/tmp/xvfb.log 2>&1 &
  for _ in $(seq 1 50); do
    [ -S "/tmp/.X11-unix/X${DISPLAY#:}" ] && break
    sleep 0.1
  done
fi

# UNVERIFIED: site list and settings location under $XDG_CONFIG_HOME, confirm on first run
exec filezilla
