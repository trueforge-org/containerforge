#!/usr/bin/env bash
set -euo pipefail

# No config is seeded: spegel takes its settings from command-line flags and env vars.
# Arguments are passed through to the binary, so the container command selects the subcommand.
# With no arguments, run the long-running `registry` subcommand (spegel rejects an empty subcommand).
if [ "$#" -eq 0 ]; then
  set -- registry
fi
cd /app
exec /app/spegel "$@"
