#!/usr/bin/env bash

export SHOKO_HOME="${SHOKO_HOME:-/config/Shoko.CLI}"

mkdir -p "${SHOKO_HOME}"

if [[ -n "${UMASK}" ]]; then
    umask "${UMASK}"
fi

cd /app/shoko-server

exec ./Shoko.CLI
