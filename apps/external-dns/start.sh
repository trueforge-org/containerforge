#!/usr/bin/env bash

mkdir -p /config
cd /config || exit 1

# Provider and source are required by external-dns. The defaults are no-op values so the
# container starts on its own. Set EXTERNAL_DNS_PROVIDER and EXTERNAL_DNS_SOURCE, or pass
# --provider and --source, for a real deployment. Flags given on the command line win over env.
export EXTERNAL_DNS_PROVIDER="${EXTERNAL_DNS_PROVIDER:-inmemory}"
export EXTERNAL_DNS_SOURCE="${EXTERNAL_DNS_SOURCE:-fake}"
# --policy must be set explicitly. upsert-only never deletes records.
export EXTERNAL_DNS_POLICY="${EXTERNAL_DNS_POLICY:-upsert-only}"

# Other flags are passed straight through.
exec /app/external-dns --metrics-address=":7979" "$@"
