# so add the published digest once the kasmvnc image exists. The tag matches apps/kasmvnc/docker-bake.hcl.
FROM ghcr.io/trueforge-org/kasmvnc:1.5.2@sha256:1231d42b0d4185c21547af4294425a36d62c0be0112adc193c82b0a3eb38a79a

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config

RUN echo "*** Installing Gridcoin Research ${VERSION} ***" && \
  case "${TARGETARCH}" in \
    amd64) \
      curl -fsSL -o /tmp/gridcoin.tar.gz \
        "https://github.com/gridcoin-community/Gridcoin-Research/releases/download/${VERSION}/gridcoinresearch-${VERSION}-x86_64.tar.gz" && \
      mkdir -p /app/gridcoin && \
      tar -xzf /tmp/gridcoin.tar.gz -C /app/gridcoin ;; \
    arm64) \
      curl -fsSL -o /tmp/gridcoin.deb \
        "https://github.com/gridcoin-community/Gridcoin-Research/releases/download/${VERSION}/gridcoinresearch-qt_${VERSION}.trixie-1_arm64.deb" && \
      mkdir -p /app/gridcoin && \
      dpkg-deb -x /tmp/gridcoin.deb /app/gridcoin ;; \
    *) \
      echo "Unsupported architecture: ${TARGETARCH}" >&2 && exit 1 ;; \
  esac && \
  # The wallet binary path is /app/gridcoin/usr/bin/gridcoinresearch-qt for the .deb layout.
  echo "*** Installing licenses ***" && \
  mkdir -p /usr/share/licenses/gridcoinwalletgui && \
  curl -fsSL -o /usr/share/licenses/gridcoinwalletgui/COPYING \
    "https://raw.githubusercontent.com/gridcoin-community/Gridcoin-Research/${VERSION}/COPYING" && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/* && \
  chmod -R 755 /app && \
  # The kasmvnc base start.sh is kept as /kasmvnc-start.sh. The local start.sh wraps it.
  mv /start.sh /kasmvnc-start.sh

USER apps
COPY --chmod=0755 . /

EXPOSE 3000 3001

VOLUME /config
