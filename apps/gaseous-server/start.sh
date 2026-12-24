#!/usr/bin/env bash
set -euo pipefail

# The app keeps its config, logs, keys and library in $HOME/.gaseous-server, and HOME is /config.
mkdir -p /config/.gaseous-server

# The app reads dbhost, dbport, dbname, dbuser and dbpass from the environment on every start (INDOCKER=1).

cd /app/gaseous-server
exec ./gaseous-server
