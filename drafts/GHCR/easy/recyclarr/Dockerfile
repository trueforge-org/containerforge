
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  RECYCLARR_CONFIG_DIR=/config \
  CRON_SCHEDULE=@daily \
  RECYCLARR_CREATE_CONFIG=false \
  COMPlus_EnableDiagnostics=0 \
  PATH="${PATH}:/app/recyclarr"

# UNVERIFIED: no upstream checksum is published for v8.8.1. The download relies on HTTPS and the pinned version.
RUN echo "*** Installing Recyclarr ***" && \
  case "${TARGETARCH}" in \
    amd64) RECYCLARR_ARCH="x64" ;; \
    arm64) RECYCLARR_ARCH="arm64" ;; \
    *) echo "Unsupported architecture: ${TARGETARCH}" && exit 1 ;; \
  esac && \
  if ! command -v xz >/dev/null 2>&1; then \
    apt-get update && \
    apt-get install -y --no-install-recommends xz-utils && \
    rm -rf /var/lib/apt/lists/*; \
  fi && \
  mkdir -p /app/recyclarr && \
  curl -o \
    /tmp/recyclarr.tar.xz -L \
    "https://github.com/recyclarr/recyclarr/releases/download/v${VERSION}/recyclarr-linux-${RECYCLARR_ARCH}.tar.xz" && \
  tar xJf \
    /tmp/recyclarr.tar.xz -C \
    /app/recyclarr/ && \
  chmod 0755 /app/recyclarr/recyclarr && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  rm -f /tmp/recyclarr.tar.xz

USER apps
COPY --chmod=0755 . /

VOLUME /config

CMD ["/start.sh"]
