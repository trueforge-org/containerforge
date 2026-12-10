#!/usr/bin/env bash

export ZO_DATA_DIR="${ZO_DATA_DIR:-/config/data}"
# Placeholder root login so the process starts without user input. Set real values in the environment.
export ZO_ROOT_USER_EMAIL="${ZO_ROOT_USER_EMAIL:-admin@example.com}"
export ZO_ROOT_USER_PASSWORD="${ZO_ROOT_USER_PASSWORD:-Placeholder-Change-Me1!}"
# UNVERIFIED: upstream runs `openobserve init-dir` at build time. The binary is assumed to create ZO_DATA_DIR itself.
mkdir -p "${ZO_DATA_DIR}"

cd /app || exit 1
exec /app/openobserve
