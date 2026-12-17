#!/usr/bin/env bash
set -eu

mkdir -p "${DATA_DIR}" /config/output /tmp/home /tmp/.cache

cd /app/stable-diffusion-webui

# CLI_ARGS is intentionally word-split into separate arguments.
# shellcheck disable=SC2086
exec /app/venv/bin/python -u webui.py \
    --listen \
    --port "${WEBUI_PORT}" \
    --skip-version-check \
    --data-dir "${DATA_DIR}" \
    --output-dir /config/output \
    ${CLI_ARGS:-}
