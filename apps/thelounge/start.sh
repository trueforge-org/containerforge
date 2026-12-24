#!/usr/bin/env bash
set -eu

# Everything in here can hold secrets, so keep new files private to the app user.
umask 077

THELOUNGE_HOME="${THELOUNGE_HOME:-/config}"
export THELOUNGE_HOME

# Without a config.js, The Lounge runs chmod on its home directory. That fails when the volume is
# owned by another user and only writable through a group, so create the file here first.
mkdir -p "$THELOUNGE_HOME"
if [ ! -e "$THELOUNGE_HOME/config.js" ]; then
    install -m 0600 /app/thelounge/defaults/config.js "$THELOUNGE_HOME/config.js"
fi

exec thelounge start
