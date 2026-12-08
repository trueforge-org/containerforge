#!/usr/bin/env bash
set -eu

export WORKDIR="${WORKDIR:-/config}"
export FLASK_APP="${FLASK_APP:-/app/prpdf/prpdf.py}"
export FLASK_RUN_HOST="${FLASK_RUN_HOST:-0.0.0.0}"
export FLASK_RUN_PORT="${FLASK_RUN_PORT:-5000}"

# Upstream keeps config/config.json, static/pdf and the archive under WORKDIR (/Archiv is linked to /config/Archiv in the image).
# settings.py writes the default config.json when it is missing, so only the directories are created here, never overwritten.
mkdir -p /config/config /config/static/pdf /config/Archiv

# /app is read-only at runtime. Run from /config so the relative autosorter.log is written to the volume.
cd "${WORKDIR}"

exec /app/venv/bin/flask run \
    --host="${FLASK_RUN_HOST}" \
    --port="${FLASK_RUN_PORT}"
