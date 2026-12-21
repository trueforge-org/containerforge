FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH

USER root

ENV \
  HOME=/config \
  TZ=Etc/UTC

RUN echo "*** Installing Monero CLI ***" && \
  case "${TARGETARCH}" in \
    amd64) monero_arch="linux-x64" ;; \
    arm64) monero_arch="linux-armv8" ;; \
    *) echo "Unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  if ! command -v bzip2 >/dev/null 2>&1; then \
    apt-get update && \
    apt-get install -y --no-install-recommends bzip2 && \
    rm -rf /var/lib/apt/lists/*; \
  fi && \
  curl -fsSL -o /tmp/monero.tar.bz2 \
    "https://downloads.getmonero.org/cli/monero-${monero_arch}-v${VERSION}.tar.bz2" && \
  mkdir -p /app/monero && \
  tar -xjf /tmp/monero.tar.bz2 -C /app/monero --strip-components=1 && \
  rm -f /tmp/monero.tar.bz2 && \
  /app/monero/monerod --version && \
  if [ -f /app/monero/LICENSE ]; then \
    install -D -m 0644 /app/monero/LICENSE /usr/share/licenses/monero-node/LICENSE; \
  fi && \
  chown -R apps:apps /app/monero && \
  chmod -R 755 /app/monero

USER apps
COPY --chmod=0755 . /

EXPOSE 18080 18089

VOLUME /config
