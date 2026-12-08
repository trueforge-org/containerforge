#!/usr/bin/env bash
set -euo pipefail

# no configuration is seeded: on an empty /config Zigbee2MQTT runs its first-run
# onboarding page on port 8080 and writes configuration.yaml itself, so it starts
# without a USB adapter; an existing configuration.yaml is never touched
export ZIGBEE2MQTT_DATA=/config

cd /app || exit 1
# UNVERIFIED: frontend host default and log directory are not confirmed; check on the first run
exec node /app/index.js
