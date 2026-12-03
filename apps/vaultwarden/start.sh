#!/usr/bin/env bash
set -euo pipefail

# Vaultwarden keeps its state in DATA_FOLDER (default /config/data) and refuses to start
# if it is missing. The data folder is a plain subdirectory of /config, so it is not a
# volume mount point and the persistence check passes with or without a mounted volume.
# Nothing is seeded and nothing is written under /app.
mkdir -p "${DATA_FOLDER:-/config/data}"

# web-vault is resolved from the working directory, so run from /app.
cd /app
exec /app/vaultwarden
