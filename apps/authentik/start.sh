#!/usr/bin/env bash
set -euo pipefail

export TMPDIR=/tmp

# Stateless outpost: nothing to seed. Its config comes from the environment.
# Placeholder defaults: the authentik server is external. Without a reachable server the outpost
# keeps retrying its config fetch and does not open its ports.
export AUTHENTIK_HOST="${AUTHENTIK_HOST:-http://127.0.0.1:9000}"
export AUTHENTIK_TOKEN="${AUTHENTIK_TOKEN:-placeholder-token}"
export AUTHENTIK_INSECURE="${AUTHENTIK_INSECURE:-false}"

exec /app/ldap
