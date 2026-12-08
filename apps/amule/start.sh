#!/usr/bin/env bash
set -euo pipefail

export HOME=/config
CONF_DIR=/config/.aMule
mkdir -p "${CONF_DIR}" /config/downloads/incoming /config/downloads/temp
cd /config

ADMIN_PASSWORD="${AMULEAPI_ADMIN_PASSWORD:-changeme}"

# amuled refuses to run without external connections, so seed a config that enables them on
# loopback only, with a random password that is shared with amuleapi.
if [[ ! -s "${CONF_DIR}/amule.conf" ]]; then
  ec_password="$(head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n')"
  ec_md5="$(printf '%s' "${ec_password}" | md5sum | cut -d' ' -f1)"
  cat > "${CONF_DIR}/amule.conf" <<CONF
[eMule]
Port=4662
UDPPort=4672
IncomingDir=/config/downloads/incoming
TempDir=/config/downloads/temp
[ExternalConnect]
AcceptExternalConnections=1
ECAddress=127.0.0.1
ECPort=4712
ECPassword=${ec_md5}
CONF
  printf '%s\n' "${ec_password}" | amuleapi --config-dir "${CONF_DIR}" --set-ec-pass-stdin
fi
printf '%s\n' "${ADMIN_PASSWORD}" | amuleapi --config-dir "${CONF_DIR}" --set-admin-pass-stdin

amuled -o &
amuled_pid=$!
trap 'kill "${amuled_pid}" 2>/dev/null || true' EXIT TERM INT

for _ in $(seq 1 60); do
  if (exec 3<>/dev/tcp/127.0.0.1/4712) 2>/dev/null; then
    break
  fi
  kill -0 "${amuled_pid}" 2>/dev/null || { echo "amuled exited during startup" >&2; exit 1; }
  sleep 1
done

amuleapi --bind 0.0.0.0 --http-port 4711 --config-dir "${CONF_DIR}" &
api_pid=$!
wait -n "${amuled_pid}" "${api_pid}"
exit $?
