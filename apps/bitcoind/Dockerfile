FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  PATH=/app/bin:${PATH}

# Verified download: SHA256SUMS from the same host (guards against corruption only, see plan section 4).
RUN set -eux; \
    case "${TARGETARCH}" in \
      amd64) ARCH=x86_64 ;; \
      arm64) ARCH=aarch64 ;; \
      *) echo "unsupported ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    BASE="https://bitcoincore.org/bin/bitcoin-core-${VERSION}"; \
    FILE="bitcoin-${VERSION}-${ARCH}-linux-gnu.tar.gz"; \
    cd /tmp; \
    curl -fsSLO "${BASE}/${FILE}"; \
    curl -fsSLO "${BASE}/SHA256SUMS"; \
    grep " ${FILE}\$" SHA256SUMS | sha256sum -c -; \
    tar -xzf "${FILE}" -C /app --strip-components=1; \
    rm -f /app/bin/bitcoin-qt /app/bin/test_bitcoin*; \
    chown -R apps:apps /app; \
    chmod -R 755 /app; \
    rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8333 8332

VOLUME /config

WORKDIR /config
