FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692
ARG TARGETARCH
ARG VERSION

ENV DEBIAN_FRONTEND=noninteractive
ENV CNI_BIN_DIR=/host/opt/cni/bin

USER root

# Checksums above come from the release's checksums.txt (SHA-256) and belong to VERSION in docker-bake.hcl.
RUN set -eu; \
    apt-get update && \
    apt-get install -y --no-install-recommends rsync && \
    case "${TARGETARCH}" in \
        amd64) ;; \
        arm64) ;; \
        *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    BARE="${VERSION#v}"; \
    mkdir -p /usr/src/multus-cni/bin /usr/share/licenses/multus-cni; \
    curl -fsSL -o /tmp/multus.tar.gz "https://github.com/k8snetworkplumbingwg/multus-cni/releases/download/${VERSION}/multus-cni_${BARE}_linux_${TARGETARCH}.tar.gz"; \
    tar -xzf /tmp/multus.tar.gz -C /tmp; \
    DIR="/tmp/multus-cni_${BARE}_linux_${TARGETARCH}"; \
    install -m 0755 "${DIR}/multus" "${DIR}/multus-daemon" "${DIR}/multus-shim" /usr/src/multus-cni/bin/; \
    cp "${DIR}/LICENSE" /usr/share/licenses/multus-cni/LICENSE; \
    cp "${DIR}/LICENSE" /usr/src/multus-cni/LICENSE; \
    rm -rf /var/lib/apt/lists/* /tmp/*

COPY --chmod=0755 . /

USER root
WORKDIR /config

CMD rsync -av --exclude=LICENSE --exclude=README.md /usr/src/multus-cni/bin/* $CNI_BIN_DIR
