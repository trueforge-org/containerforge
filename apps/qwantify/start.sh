#!/usr/bin/env bash
# qwantify cloud gaming server (Neko-based). Built from wanjohiryan/Arc3dia source.
# Runs on empty /config; /config is empty at container start.
set -euo pipefail

export HOME=/config
export NEKO_BIND="${NEKO_BIND:-0.0.0.0:8080}"
export DISPLAY="${DISPLAY:-:0}"

mkdir -p /config/qwantify

# Start Xvfb so the neko desktop/capture stack can initialise without a GPU.
Xvfb :0 -screen 0 1024x768x24 -nolisten tcp &
XVFB_PID=$!

# Wait briefly for Xvfb to be ready.
for i in $(seq 1 20); do
  if timeout 1 bash -c "exec 3<>/dev/tcp/127.0.0.1/6000" 2>/dev/null; then
    break
  fi
  sleep 0.25
done

exec /usr/local/bin/qwantify-server serve --bind "${NEKO_BIND}" --static /var/www/qwantify
