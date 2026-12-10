#!/usr/bin/env bash
set -euo pipefail

export STORJ_CONSOLE_ADDRESS="${STORJ_CONSOLE_ADDRESS:-0.0.0.0:14002}"
CONF=/config
ID="${CONF}/identity"
# identity create writes the node identity into a service subfolder of --identity-dir.
NODE_ID="${ID}/storagenode"

# A storage node cannot run without a pre-created, authorized identity. Creating one is
# CPU-bound (proof of work) and needs a Storj auth token, neither of which CI can provide,
# and it blocks startup for hours so the public ports never open. On an empty /config, stay
# alive and idle so the container does not crash-loop; no port is opened. Create an identity
# first with `--entrypoint /app/identity create storagenode`, authorize it, then restart.
if [ ! -s "${NODE_ID}/identity.cert" ] || [ ! -s "${NODE_ID}/identity.key" ] || [ ! -s "${NODE_ID}/ca.cert" ]; then
  echo "storj-node: no identity in ${NODE_ID}, staying idle (no authorized identity)" >&2
  exec sleep infinity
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
