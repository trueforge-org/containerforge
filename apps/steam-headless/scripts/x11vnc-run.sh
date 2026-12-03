#!/usr/bin/env bash
set -euo pipefail

args=(-display :55 -forever -shared -noxdamage -localhost -rfbport 5900)

if [[ -n "${WEBUI_PASS}" ]]; then
  x11vnc -storepasswd "${WEBUI_PASS}" /tmp/x11vnc.pass >/dev/null
  args+=(-rfbauth /tmp/x11vnc.pass)
else
  args+=(-nopw)
fi

exec x11vnc "${args[@]}"
