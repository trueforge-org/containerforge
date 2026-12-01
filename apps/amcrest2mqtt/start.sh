#!/usr/bin/env bash

# All configuration is read by the app from the environment (see settings.yaml).
# When a required variable is missing, report it and idle instead of exiting.
missing=""
for v in AMCREST_HOST AMCREST_PASSWORD MQTT_USERNAME; do
  if [ -z "${!v:-}" ]; then
    missing="${missing} ${v}"
  fi
done
if [ -n "${missing}" ]; then
  echo "[amcrest2mqtt] ERROR: required environment variable(s) not set:${missing}" >&2
  echo "[amcrest2mqtt] Waiting for configuration; the app is not started until they are set." >&2
  # Stay alive instead of crash-looping; the app has no useful work without configuration.
  trap 'exit 0' TERM INT
  while true; do
    sleep 3600 &
    wait $!
  done
fi

cd /app/amcrest2mqtt/src
exec /app/venv/bin/python -u /app/amcrest2mqtt/src/amcrest2mqtt.py
