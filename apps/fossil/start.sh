#!/usr/bin/env bash
set -euo pipefail

export HOME=/config
export TMPDIR=/tmp
export USER="${USER:-apps}"

FOSSIL_PORT="${FOSSIL_PORT:-8080}"
REPO_FILE="/config/repos/default.fossil"

mkdir -p /config/repos

# Create the default repository only on first start, never overwrite it.
if [ ! -f "${REPO_FILE}" ]; then
    fossil new "${REPO_FILE}"
fi

exec fossil server --port "${FOSSIL_PORT}" "${REPO_FILE}"
