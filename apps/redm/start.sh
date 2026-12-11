#!/usr/bin/env bash
set -euo pipefail

SERVER_DIR="${SERVER_DIR:-/config/serverfiles}"
SRV_ADR="${SRV_ADR:-https://runtime.fivem.net/artifacts/fivem/build_proot_linux/master/}"
mkdir -p "${SERVER_DIR}"

# First start: fetch the FXServer runtime artifact into /config using /tmp as scratch.
# RedM is token-gated (needs a Cfx.re licence key) and downloads its runtime at first
# start, so it cannot be verified as a live process in CI. If the artifact index or
# download is unavailable, keep the container alive for exec/log checks instead of
# crashing.
if [[ ! -x "${SERVER_DIR}/run.sh" ]]; then
    echo "redm: fetching runtime artifact from ${SRV_ADR}"
    index="$(curl -fsSL "${SRV_ADR}" 2>/dev/null || true)"
    url="$(printf '%s' "${index}" | grep -oE 'https://cfx-downloads\.akamaized\.net/prod/[^"]*fx\.tar\.xz' | head -n 1 || true)"
    if [[ -z "${url}" ]]; then
        echo "redm: artifact index unavailable; keeping container alive" >&2
        exec sleep infinity
    fi
    scratch="$(mktemp -d /tmp/redm-XXXXXX)" || exit 1
    if ! curl -fL -o "${scratch}/fx.tar.xz" "${url}"; then
        echo "redm: artifact download failed; keeping container alive" >&2
        rm -rf "${scratch}"
        exec sleep infinity
    fi
    tar -xJf "${scratch}/fx.tar.xz" -C "${SERVER_DIR}" || exit 1
    rm -rf "${scratch}"
fi

cd "${SERVER_DIR}" || exit 1
exec "${SERVER_DIR}/run.sh"
