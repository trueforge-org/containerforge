#!/usr/bin/env bash

# mysql-workbench is a desktop GUI; it needs an X server to start. Use xvfb-run
# (X virtual framebuffer) so the container starts headlessly in CI, falling back
# to the real DISPLAY/WAYLAND_DISPLAY when one is provided.
mkdir -p /config/.mysql/workbench /tmp/.cache

export HOME=/config
export XDG_CACHE_HOME=/tmp/.cache

cd /config || exit 1
if [[ -n "${DISPLAY:-}" || -n "${WAYLAND_DISPLAY:-}" ]]; then
  exec /usr/bin/mysql-workbench
else
  exec xvfb-run -a -- /usr/bin/mysql-workbench
fi
