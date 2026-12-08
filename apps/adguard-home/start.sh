#!/usr/bin/env bash

mkdir -p /config/work

# Seed an unprivileged config on first start so AdGuard Home does not demand administrator
# rights for its first launch. DNS listens on 5353, the web UI on 3000.
# Placeholder login: admin / changeme (bcrypt). Change it in the UI after first start.
if [ ! -s /config/AdGuardHome.yaml ]; then
  cat > /config/AdGuardHome.yaml <<'YAML'
schema_version: 35
http:
  address: 0.0.0.0:3000
users:
  - name: admin
    password: $2y$10$qLGyc6x3BuRbUnTUv.xw.uqKYjmvfqJZrwHDew1gRZqgUTIYPvPrS
dns:
  bind_hosts:
    - 0.0.0.0
  port: 5353
  upstream_dns:
    - https://dns10.quad9.net/dns-query
  bootstrap_dns:
    - 9.9.9.10
    - 149.112.112.10
YAML
fi

exec /app/AdGuardHome --no-check-update \
  -c /config/AdGuardHome.yaml \
  -w /config/work
