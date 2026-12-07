#!/usr/bin/env bash


mkdir -p /config/sia

# Secure default: the API binds to localhost and keeps its auth.
# siad refuses a non-localhost API address unless --disable-api-security is passed.
# TEST_MODE=true (CI only) binds the API to all interfaces and disables API security.
# Gateway and RHP ports (9981-9983) use siad defaults (UNVERIFIED for this commit).
# SIA_WALLET_PASSWORD is read from the environment by siad and is never echoed here.
api_addr="localhost:9980"
extra_args=()
if [ "${TEST_MODE}" = "true" ]; then
  api_addr=":9980"
  extra_args+=(--disable-api-security)
fi
exec /app/siad/siad -d /config/sia --api-addr "${api_addr}" "${extra_args[@]}"
