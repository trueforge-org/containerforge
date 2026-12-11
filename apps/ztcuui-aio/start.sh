#!/bin/bash
set -euo pipefail

# State lives in /config through symlinks made at build time:
# /var/lib/zerotier-one, /etc/zt-mkworld and /opt/key-networks/ztncui/etc.
mkdir -p /config/zerotier-one /config/zt-mkworld /config/ztncui-etc/storage /config/ztncui-etc/tls /config/ztncui-etc/httpfs

MYDOMAIN="${MYDOMAIN:-ztncui.docker.test}"
# Placeholder login password, change it with ZTNCUI_PASSWD
ZTNCUI_PASSWD="${ZTNCUI_PASSWD:-password}"

# The controller runs unprivileged (-U): no root and no /dev/net/tun, so it
# manages networks but does not join them.
zerotier-one -U &
zt_pid=$!

for _ in $(seq 1 60); do
  [[ -s /config/zerotier-one/authtoken.secret ]] && break
  if ! kill -0 "${zt_pid}" 2>/dev/null; then
    echo "zerotier-one exited before it wrote its auth token" >&2
    exit 1
  fi
  sleep 1
done

cd /opt/key-networks/ztncui

if [[ ! -f etc/passwd ]]; then
  echo "Generating the default password file"
  (cd etc && ZTNCUI_PASSWD="${ZTNCUI_PASSWD}" argon2g)
fi

if [[ ! -f etc/tls/fullchain.pem || ! -f etc/tls/privkey.pem ]]; then
  echo "Generating a self-signed TLS certificate for ${MYDOMAIN}"
  (
    cd etc/tls
    minica -domains "${MYDOMAIN}"
    cat "${MYDOMAIN}/cert.pem" minica.pem > fullchain.pem
    cp -f "${MYDOMAIN}/key.pem" privkey.pem
    cp -f minica.pem ../httpfs/ca.pem
  )
fi

unset ZTNCUI_PASSWD
export NODE_ENV=production HTTPS_PORT="${HTTPS_PORT:-3443}" HTTP_ALL_INTERFACES="${HTTP_ALL_INTERFACES:-yes}" MYADDR="${MYADDR:-127.0.0.1}"
exec ./ztncui
