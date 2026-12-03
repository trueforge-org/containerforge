#!/usr/bin/env bash
set -euo pipefail

export STORJ_CONSOLE_ADDRESS="${STORJ_CONSOLE_ADDRESS:-0.0.0.0:14002}"
CONF=/config
ID="${CONF}/identity"
# identity create writes the node identity into a service subfolder of --identity-dir.
NODE_ID="${ID}/storagenode"

# First start on an empty /config: create the node identity. It is written once and never
# overwritten. Creation is CPU-bound (default difficulty) and can take several minutes.
# The identity must still be authorized with a token before the node is accepted (docs.storj.io/node).
if [ ! -s "${NODE_ID}/identity.cert" ] || [ ! -s "${NODE_ID}/identity.key" ] || [ ! -s "${NODE_ID}/ca.cert" ]; then
  echo "storj-node: no identity in ${NODE_ID}, creating one now (first start)" >&2
  /app/identity create storagenode --identity-dir "${ID}" >&2
fi

# The node refuses to run without an operator wallet. PLACEHOLDER zero address so the container can
# start on its own; set WALLET to your own address, otherwise earnings are not paid to you.
WALLET="${WALLET:-0x0000000000000000000000000000000000000000}"

args=(--config-dir "${CONF}" --identity-dir "${NODE_ID}")
if [ -n "${STORAGE:-}" ]; then args+=("--storage.allocated-disk-space=${STORAGE}"); fi
if [ -n "${ADDRESS:-}" ]; then args+=("--contact.external-address=${ADDRESS}"); fi
if [ -n "${EMAIL:-}" ]; then args+=("--operator.email=${EMAIL}"); fi
if [ -n "${WALLET:-}" ]; then args+=("--operator.wallet=${WALLET}"); fi
if [ -n "${LOG_LEVEL:-}" ]; then args+=("--log.level=${LOG_LEVEL}"); fi

# First start on a fresh config volume: create config.yaml (what SETUP=true does upstream).
# setup only runs while config.yaml is absent; an existing identity is never overwritten.
if [ ! -e "${CONF}/config.yaml" ]; then
  /app/storagenode setup "${args[@]}"
fi

exec /app/storagenode run "${args[@]}"
