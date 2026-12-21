#!/usr/bin/env bash
set -euo pipefail

# Qinglong writes to its own tree (.env, shell/preload, .tmp), and /app is read-only.
# Build a writable tree in /tmp that links the read-only parts back to /app/qinglong.
QL_SRC=/app/qinglong
export QL_DIR=/tmp/qinglong
export QL_DATA_DIR=/config/data

mkdir -p "${QL_DATA_DIR}" "${QL_DIR}/.tmp"
# /home/apps/.ssh links here (see the Dockerfile).
mkdir -p /config/.ssh
chmod 700 /config/.ssh

for entry in "${QL_SRC}"/* "${QL_SRC}"/.[!.]*; do
  [ -e "${entry}" ] || continue
  name="$(basename "${entry}")"
  case "${name}" in
    shell|data|.env|.tmp) continue ;;
  esac
  ln -sfn "${entry}" "${QL_DIR}/${name}"
done
ln -sfn "${QL_DATA_DIR}" "${QL_DIR}/data"

# shell/preload is written at runtime, so shell/ is a real copy.
rm -rf "${QL_DIR}/shell"
cp -r "${QL_SRC}/shell" "${QL_DIR}/shell"

if [ ! -f "${QL_DIR}/.env" ]; then
  cp "${QL_SRC}/.env.example" "${QL_DIR}/.env"
fi

cd "${QL_DIR}"
exec node "${QL_DIR}/static/build/app.js"
