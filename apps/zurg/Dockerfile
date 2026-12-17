FROM ghcr.io/trueforge-org/ubuntu:26.4@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config

RUN echo "*** Installing zurg ${VERSION} ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends unzip && \
  case "${TARGETARCH}" in \
    amd64) ;; \
    arm64) ;; \
    *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/zurg.zip \
    "https://github.com/debridmediamanager/zurg-public/releases/download/v${VERSION}/zurg-v${VERSION}-linux-${TARGETARCH}.zip" && \
  mkdir -p /app/zurg && \
  unzip -o /tmp/zurg.zip zurg -d /app/zurg && \
  chmod 0755 /app/zurg/zurg && \
  chown -R root:root /app && chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/zurg.zip /var/lib/apt/lists/*

USER apps
COPY --chmod=0755 . /
WORKDIR /config

EXPOSE 9999

VOLUME /config
