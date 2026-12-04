#!/usr/bin/env bash
set -euo pipefail

# Persistent state only. Nothing is written to /app.
mkdir -p /config/tv-logos
export TMPDIR=/tmp

# The database is the postgresql dependency. Defaults match its settings.yaml placeholders.
export POSTGRES_HOST="${POSTGRES_HOST:-postgresql}"
export POSTGRES_DB="${POSTGRES_DB:-MYPOSTGRESDB}"
export POSTGRES_USER="${POSTGRES_USER:-MYPOSTGRESUSER}"
export POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-MYPOSTGRESPASSWORD}"

cd /app
exec dotnet /app/StreamMaster.API.dll
