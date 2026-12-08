#!/usr/bin/env bash

set -euo pipefail

# The database is a single file under /config (storm/bolt opens it as a file, not a directory).
mkdir -p /config

# Listen on all interfaces so other containers can reach it (the source default is 0.0.0.0:8000; set explicitly).
exec /app/shorturl/shorturl -bind 0.0.0.0:8000 -dbpath /config/urls.db
