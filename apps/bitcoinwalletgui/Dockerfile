
FROM ghcr.io/trueforge-org/kasmvnc:1.5.2@sha256:18f6b6d26b0cbdda4757c64767cac4e6091e11df303d2b5632458ccc6f6532ea

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  XDG_CACHE_HOME=/tmp/cache \
  QT_QPA_PLATFORM=xcb

RUN echo "*** Installing Qt runtime libraries ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libgl1 \
    libfontconfig1 \
    libxcb-cursor0 \
    libxcb-xinerama0 \
    libxkbcommon-x11-0 && \
  rm -rf /var/lib/apt/lists/*

# Checksum: the line for this tarball is checked against the upstream SHA256SUMS file.
# The 32.1 tarball has no COPYING file, and license copies are not shipped in images, so none is extracted.
RUN echo "*** Installing Bitcoin Core ${VERSION} ***" && \
  case "${TARGETARCH}" in \
    amd64) BTC_ARCH="x86_64-linux-gnu" ;; \
    arm64) BTC_ARCH="aarch64-linux-gnu" ;; \
    *) echo "unsupported arch ${TARGETARCH}" && exit 1 ;; \
  esac && \
  mkdir -p /app /tmp/btc && \
  cd /tmp/btc && \
  TARBALL="bitcoin-${VERSION}-${BTC_ARCH}.tar.gz" && \
  curl -fsSL -o "${TARBALL}" "https://bitcoincore.org/bin/bitcoin-core-${VERSION}/${TARBALL}" && \
  curl -fsSL -o SHA256SUMS "https://bitcoincore.org/bin/bitcoin-core-${VERSION}/SHA256SUMS" && \
  grep -F "${TARBALL}" SHA256SUMS | sha256sum -c - && \
  tar xzf "${TARBALL}" --strip-components=1 -C /app && \
  cd / && \
  rm -rf /tmp/btc && \
  chown -R apps:apps /app

USER apps
COPY --chmod=0755 . /

EXPOSE 3000 3001

VOLUME /config
