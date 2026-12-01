#!/usr/bin/env bash
set -euo pipefail

# SCHEDULE is a CLI flag (not a config-file key), so this default is safe with a user's ddns-route53.yml.
# Without a schedule upstream runs once and exits (a restart loop under an orchestrator).
export SCHEDULE="${SCHEDULE:-*/30 * * * *}"

# Env values may override the config file, so the record defaults below are only applied in env-only mode.
args=()
if [ -f /config/ddns-route53.yml ]; then
  args+=(--config /config/ddns-route53.yml)
elif [ -z "${DDNSR53_ROUTE53_HOSTEDZONEID:-}" ] || [ -z "${DDNSR53_ROUTE53_RECORDSSET_0_NAME:-}" ]; then
  echo "Please set DDNSR53_ROUTE53_HOSTEDZONEID and DDNSR53_ROUTE53_RECORDSSET_0_NAME (plus AWS credentials) or mount /config/ddns-route53.yml. Idling."
  exec sleep infinity
else
  # Env-only mode: the record defaults are safe here because no config file is read.
  export DDNSR53_ROUTE53_RECORDSSET_0_TYPE="${DDNSR53_ROUTE53_RECORDSSET_0_TYPE:-A}"
  export DDNSR53_ROUTE53_RECORDSSET_0_TTL="${DDNSR53_ROUTE53_RECORDSSET_0_TTL:-300}"
fi

exec /app/ddns-route53 ${args[@]+"${args[@]}"}
