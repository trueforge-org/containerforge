#!/usr/bin/env bash
set -euo pipefail

# SCHEDULE is needed, or upstream runs once and exits (a restart loop under an orchestrator).
export SCHEDULE="${SCHEDULE:-*/30 * * * *}"
export LOG_LEVEL="${LOG_LEVEL:-info}"

args=()
if [ -f /config/ddns-route53.yml ]; then
  args+=(--config /config/ddns-route53.yml)
elif [ -z "${DDNSR53_HOSTEDZONES_0_ID:-}" ] || [ -z "${DDNSR53_HOSTEDZONES_0_RECORDS_0_NAME:-}" ]; then
  echo "Please set DDNSR53_HOSTEDZONES_0_ID and DDNSR53_HOSTEDZONES_0_RECORDS_0_NAME (plus AWS credentials) or mount /config/ddns-route53.yml. Idling."
  exec sleep infinity
else
  # Env-only mode. Env overrides the config file, so these defaults must not apply to a user's yml.
  export DDNSR53_HOSTEDZONES_0_RECORDS_0_TYPE="${DDNSR53_HOSTEDZONES_0_RECORDS_0_TYPE:-A}"
  export DDNSR53_HOSTEDZONES_0_RECORDS_0_TTL="${DDNSR53_HOSTEDZONES_0_RECORDS_0_TTL:-300}"
fi

exec /app/ddns-route53 "${args[@]}"
