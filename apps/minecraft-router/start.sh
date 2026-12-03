#!/usr/bin/env bash
set -euo pipefail

# Routing is set by mc-router flags or the env names it reads itself (for example MAPPING and DEFAULT).
cd /app
exec /app/mc-router "$@"
