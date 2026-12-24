#!/usr/bin/env bash
# Runs the budge backend behind nginx. nginx serves the frontend on port 5000.
set -euo pipefail

mkdir -p /tmp/nginx

# typeorm reads ormconfig.js from the current directory. A failed migration stops the container.
cd /app/www/public/backend/build
/app/www/public/backend/node_modules/.bin/typeorm migration:run

# Run both servers as children. When one of them stops, stop the other and exit, so the container never runs half dead.
pids=()
stopping=0
trap 'stopping=1; kill -TERM "${pids[@]}" 2>/dev/null || true' TERM INT

# The backend listens on a socket, because on a port it would accept connections from outside the container.
cd /app/www/public/backend
rm -f /tmp/budge.sock
PORT=/tmp/budge.sock node build/src/server.js &
pids+=($!)
nginx -e stderr -c /defaults/nginx.conf -g 'daemon off;' &
pids+=($!)

if [[ "${stopping}" -eq 0 ]]; then
    wait -n || true
fi
if [[ "${stopping}" -eq 1 ]]; then
    kill -TERM "${pids[@]}" 2>/dev/null || true
    wait || true
    exit 0
fi

echo "nginx or the budge backend stopped unexpectedly, stopping the container" >&2
kill -TERM "${pids[@]}" 2>/dev/null || true
wait || true
exit 1
