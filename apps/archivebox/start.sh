#!/usr/bin/env bash
set -euo pipefail

export DATA_DIR=/config/data
export XDG_CONFIG_HOME=/config/xdg/config
# sonic is a prebuilt x86_64-only binary with no cargo fallback in this image, so its worker cannot start on arm64
export SEARCH_BACKEND_ENGINE="${SEARCH_BACKEND_ENGINE:-sqlite}"
export SEARCH_BACKEND_SONIC_ENABLED="${SEARCH_BACKEND_SONIC_ENABLED:-false}"

mkdir -p "${DATA_DIR}" "${XDG_CONFIG_HOME}"
cd "${DATA_DIR}"

# first start only: create the index and default config, keep existing data untouched
if [ ! -f "${DATA_DIR}/index.sqlite3" ]; then
    echo "New install detected, initialising ArchiveBox data in ${DATA_DIR}"
    # no --setup: it runs the plugin installer, which needs root for apt and fails as the apps user
    archivebox init
fi

# bind all interfaces so other containers can reach the web UI
exec archivebox server 0.0.0.0:5797
