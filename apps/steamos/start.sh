#!/usr/bin/env bash
set -euo pipefail

# Persistent state under /config; cache is ephemeral.
mkdir -p /tmp/.cache

# Hand over to the KasmVNC base start script (saved at build time), which starts the
# desktop, nginx and kclient on ports 3000/3001.
exec /usr/local/bin/kasmvnc-start.sh "$@"
