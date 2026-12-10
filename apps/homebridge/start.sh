#!/usr/bin/env bash
set -euo pipefail

mkdir -p /config/node_modules /config/npm

# Seed a default config on first start so homebridge listens on the declared
# port (8581) instead of a random port. Never overwrite existing user state.
if [[ ! -f /config/config.json ]]; then
  cat > /config/config.json <<'EOF'
{
  "bridge": {
    "name": "Homebridge",
    "username": "CC:22:3D:EE:CE:30",
    "port": 8581,
    "pin": "031-45-154"
  },
  "description": "Homebridge",
  "platforms": [],
  "accessories": []
}
EOF
fi

cd /config
echo "Starting Homebridge on port 8581"
exec homebridge -U /config
