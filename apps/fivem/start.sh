#!/usr/bin/env bash
set -euo pipefail

SERVER_DIR="${SERVER_DIR:-/config/server}"
RUNTIME_DIR="/opt/fivem-runtime"
mkdir -p "${SERVER_DIR}"
cd "${SERVER_DIR}"

# Seed the runtime baked into the image (pinned by sha256 in the Dockerfile) into /config only when it is
# missing. The runtime writes next to itself, so it must live in /config, not in the read-only /opt.
if [[ ! -x ./run.sh ]]; then
  cp -R "${RUNTIME_DIR}/." "${SERVER_DIR}/"
fi

SERVER_KEY="${SERVER_KEY:-placeholder_fivem_license_key}"
if [[ "${SERVER_KEY}" == "placeholder_fivem_license_key" ]]; then
  echo "fivem: SERVER_KEY is the placeholder value; set a real key from https://portal.cfx.re/servers/registration-keys" >&2
fi

# Keep the key out of the process list: write it to a 0600 file under /tmp and exec the server with +exec.
# UNVERIFIED: the convar name sv_licenseKey and that the server reads it from a cfg file.
# The file stays in the ephemeral /tmp after exec, so a follow-up should delete it once the server has read it.
keycfg="/tmp/fivem-key.cfg"
(
  umask 077
  escaped="${SERVER_KEY//\\/\\\\}"
  escaped="${escaped//\"/\\\"}"
  printf 'set sv_licenseKey "%s"\n' "${escaped}" > "${keycfg}"
)

# Run in the foreground (exec, so signals reach the server).
exec ./run.sh +exec "${keycfg}" +exec "${GAME_CONFIG:-server.cfg}" ${START_VARS:-}
