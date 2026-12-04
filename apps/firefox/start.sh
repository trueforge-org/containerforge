#!/usr/bin/env bash
# shellcheck shell=bash

export HOME=/config
export DISPLAY=:99
DISPLAY_WIDTH="${DISPLAY_WIDTH:-1920}"
DISPLAY_HEIGHT="${DISPLAY_HEIGHT:-1080}"

# Persistent state goes to /config. Sockets and scratch go to /tmp.
mkdir -p /config/profile /tmp/.cache

# Virtual X display for Firefox. Xvfb runs in the background, Firefox replaces this shell.
Xvfb "${DISPLAY}" -nolisten tcp -screen 0 "${DISPLAY_WIDTH}x${DISPLAY_HEIGHT}x24" &

# Wait for the X socket before starting Firefox.
DISPLAY_NUM="${DISPLAY#:}"
for _ in $(seq 1 50); do
    [[ -S "/tmp/.X11-unix/X${DISPLAY_NUM}" ]] && break
    sleep 0.2
done

cd /config || exit 1

exec /app/firefox/firefox \
    --profile /config/profile \
    --no-remote
