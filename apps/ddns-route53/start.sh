#!/usr/bin/env bash
set -euo pipefail

# Env values override the config file, so a default must not replace a value the user set in ddns-route53.yml.
args=()
if [ -f /config/ddns-route53.yml ]; then
  args+=(--config /config/ddns-route53.yml)
  # Without a schedule upstream runs once and exits (a restart loop under an orchestrator).
  if ! grep -q '^[[:space:]]*schedule:' /config/ddns-route53.yml; then
    export SCHEDULE="${SCHEDULE:-*/30 * * * *}"
  fi
elif [ -z "${DDNSR53_ROUTE53_HOSTEDZONEID:-}" ] || [ -z "${DDNSR53_ROUTE53_RECORDSSET_0_NAME:-}" ]; then
  echo "Please set DDNSR53_ROUTE53_HOSTEDZONEID and DDNSR53_ROUTE53_RECORDSSET_0_NAME (plus AWS credentials) or mount /config/ddns-route53.yml. Idling."
  exec sleep infinity
else
  # Env-only mode: the defaults are safe here because no config file is read.
  export SCHEDULE="${SCHEDULE:-*/30 * * * *}"
  export DDNSR53_ROUTE53_RECORDSSET_0_TYPE="${DDNSR53_ROUTE53_RECORDSSET_0_TYPE:-A}"
  export DDNSR53_ROUTE53_RECORDSSET_0_TTL="${DDNSR53_ROUTE53_RECORDSSET_0_TTL:-300}"
fi

exec /app/ddns-route53 ${args[@]+"${args[@]}"}
