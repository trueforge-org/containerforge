#!/usr/bin/env bash
set -eu

# Persistent state (key material) lives in /config. Create it only when missing.
# The chart uses /state with "-state state". This image uses /config instead.
mkdir -p /config/state
cd /config

# Transport options are written to /tmp on every start (never /config), so the password from the environment
# always applies. The values are JSON-escaped so special characters do not break the file.
umask 077
esc() { printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }
OPTIONS_FILE=/tmp/shapeshifter-options.json
printf '{"shadow": {"password": "%s", "cipherName": "%s"}}\n' \
    "$(esc "${SHADOW_PASSWORD:-}")" "$(esc "${SHADOW_CIPHER:-DarkStar}")" > "${OPTIONS_FILE}"

# Flags match shapeshifter-dispatcher v3.0.1 (main.go). v3.0.1 only ships the shadow, Replicant and Starbridge
# server listeners, so obfs4 is not available. -target is the OR address the server dials per connection.
# Nothing listens on 127.0.0.1:3333 in this image, so connections fail with a logged error; the bind listener still opens.
exec /app/shapeshifter-dispatcher \
    -transparent \
    -server \
    -state /config/state \
    -target 127.0.0.1:3333 \
    -transports shadow \
    -bindaddr shadow-0.0.0.0:2222 \
    -optionsFile "${OPTIONS_FILE}" \
    -logLevel DEBUG \
    -enableLogging
