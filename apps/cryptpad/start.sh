#!/usr/bin/env bash
set -euo pipefail

cd /app/cryptpad

# Runtime state lives in /config. The build already ran the frontend build, so start.sh does not run it again.
mkdir -p /config/config /config/blob /config/block /config/customize /config/data /config/datastore

# Seed config only when missing. Never overwrite operator edits.
if [ ! -s /config/config/config.js ]; then
    cp /app/cryptpad/config.default/config.example.js /config/config/config.js
fi

# The packaged infra.example.js starts two nodes of each type on "localhost". That cluster never finishes
# starting in one container: "localhost" resolves to ::1 for listen() but 127.0.0.1 for connect(), so peers
# never connect. Seed a single-node topology that listens on all interfaces, as the start-script rules require.
if [ ! -s /config/config/infra.js ]; then
    cat > /config/config/infra.js <<'EOF'
module.exports = {
    "public": {
        origin: "http://localhost:3000",
        sandboxOrigin: "http://localhost:3001",
        httpHost: "0.0.0.0",
        httpPort: 3000,
        httpSafePort: 3001,
        externalWebsocketURL: undefined,
        fileHost: undefined,
        httpServerId: "",
    },
    "front": [ { host: "0.0.0.0", port: 3010 } ],
    "core": [ { host: "0.0.0.0", port: 3020 } ],
    "storage": [ { host: "0.0.0.0", port: 3030, wsPort: 3040 } ]
};
EOF
fi

# exec so the server receives signals.
exec npm start
