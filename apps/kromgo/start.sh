#!/usr/bin/env bash

mkdir -p /config

# Seed the example config only when missing, never overwrite user state
cp -n /defaults/config.yaml /config/config.yaml

# kromgo refuses to start without a Prometheus URL. The placeholder lets it start on its own; set the real URL in the environment.
export KROMGO_PROMETHEUS_URL="${KROMGO_PROMETHEUS_URL:-http://prometheus:9090}"

cd /config
exec /app/kromgo
