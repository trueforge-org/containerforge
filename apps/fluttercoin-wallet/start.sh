#!/usr/bin/env bash
set -euo pipefail

export HOME=/config

mkdir -p /config/data

# The daemon refuses to start with -server unless fluttercoin.conf in the data dir sets rpcpassword.
# Generate a random RPC password once and keep it in /config, so restarts reuse it.
CONF=/config/data/fluttercoin.conf
if ! grep -q '^rpcpassword=' "${CONF}" 2>/dev/null; then
  (
    umask 077
    grep -q '^rpcuser=' "${CONF}" 2>/dev/null || echo "rpcuser=fluttercoinrpc" >> "${CONF}"
    echo "rpcpassword=$(od -An -tx1 -N24 /dev/urandom | tr -d ' \n')" >> "${CONF}"
  )
fi

exec /app/fluttercoin/bin/fluttercoind \
  -datadir=/config/data \
  -printtoconsole \
  -bind=0.0.0.0
