#!/usr/bin/env bash


mkdir -p /config/sia

# siad refuses to bind --api-addr to all interfaces (:9980) without --disable-api-security,
# so the API keeps its auth disabled (matching upstream's ENTRYPOINT, decision R2 in plan.md).
# Gateway and RHP ports (9981-9983) use siad defaults (UNVERIFIED for this commit).
# SIA_WALLET_PASSWORD is read from the environment by siad and is never echoed here.
exec /app/siad/siad -d /config/sia --disable-api-security --api-addr ":9980"
