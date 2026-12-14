#!/usr/bin/env bash
# Any FLEXO_* variable switches flexo from /etc/flexo/flexo.toml to env-only config, and flexo then unwraps
# every required value. So all of them are exported here with defaults from upstream flexo.toml
# (the [mirrors_auto] values come from the planning notes).
# Predefined mode is the default: flexo skips the slow mirror latency tests and binds its port
# immediately, so the container starts reliably even without internet at first start.
# To use auto mode, set FLEXO_MIRROR_SELECTION_METHOD=auto (and ensure the required
# FLEXO_MIRRORS_AUTO_* variables are set, or flexo will panic on unwrap()).
set -euo pipefail

: "${FLEXO_CACHE_DIRECTORY:=/config/cache/pkg}"
: "${FLEXO_MIRRORLIST_FALLBACK_FILE:=/config/cache/state/mirrorlist}"
: "${FLEXO_MIRRORLIST_LATENCY_TEST_RESULTS_FILE:=/config/cache/state/latency_test_results.json}"
: "${FLEXO_PORT:=7878}"
: "${FLEXO_LISTEN_IP_ADDRESS:=0.0.0.0}"
: "${FLEXO_MIRROR_SELECTION_METHOD:=predefined}"
: "${FLEXO_MIRRORS_PREDEFINED:=['https://mirrors.edge.kernel.org/archlinux/']}"
: "${FLEXO_NUM_VERSIONS_RETAIN:=3}"

export FLEXO_CACHE_DIRECTORY FLEXO_MIRRORLIST_FALLBACK_FILE FLEXO_MIRRORLIST_LATENCY_TEST_RESULTS_FILE \
  FLEXO_PORT FLEXO_LISTEN_IP_ADDRESS FLEXO_MIRROR_SELECTION_METHOD FLEXO_MIRRORS_PREDEFINED \
  FLEXO_NUM_VERSIONS_RETAIN

# Only mkdir runs here, so restarts are safe. Nothing is written to /app.
# /tmp/flexo/uncacheable is hard-coded in flexo and lives on the tmpfs.
mkdir -p "${FLEXO_CACHE_DIRECTORY}" \
  "$(dirname "${FLEXO_MIRRORLIST_FALLBACK_FILE}")" \
  "$(dirname "${FLEXO_MIRRORLIST_LATENCY_TEST_RESULTS_FILE}")" \
  /tmp/flexo/uncacheable

exec /usr/bin/flexo
