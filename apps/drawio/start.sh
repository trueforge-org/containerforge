#!/usr/bin/env bash
set -e

# The upstream script reads the DRAWIO_* variables and starts the server on 8080 (http) and 8443 (https).
exec /app/drawio/server/selfhost/entrypoint.sh
