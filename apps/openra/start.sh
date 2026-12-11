#!/usr/bin/env bash

# Upstream keeps its data in ~/.openra. HOME=/config maps that to /config/.openra.
mkdir -p /config/.openra/Logs /config/.openra/maps

cd /app/openra/usr/lib/openra || exit 1
echo "Starting OpenRA dedicated server on port 1234"
exec ./OpenRA.Server Game.Mod=ra
