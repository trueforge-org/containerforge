#!/usr/bin/env bash
set -euo pipefail

WORLD_NAME="${TERRARIA_WORLD_NAME:-world}"
MAX_PLAYERS="${TERRARIA_MAX_PLAYERS:-8}"
WORLD_SIZE="${TERRARIA_WORLD_SIZE:-2}"

# All state goes under /config. /app/tshock is read-only at runtime.
mkdir -p /config/worlds /config/tshock
cd /config

WORLD="/config/worlds/${WORLD_NAME}.wld"
ARGS=(-port 7777 -maxplayers "${MAX_PLAYERS}" -worldpath /config/worlds)
if [ -f "${WORLD}" ]; then
  ARGS+=(-world "${WORLD}")
else
  # First start: create the world.
  ARGS+=(-autocreate "${WORLD_SIZE}" -world "${WORLD}")
fi

# The release zip ships the TShock.Server apphost (framework-dependent, net9.0); DOTNET_ROOT points at the runtime.
exec /app/tshock/TShock.Server "${ARGS[@]}"
