FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  GOCACHE=/tmp/go-build \
  WEBP_EXHAUST_PATH=/tmp/exhaust

# The libheif AOM plugins match the upstream runtime. Unpinned: the app version is not tied to these packages.
RUN set -eux; \
  apt-get update; \
  apt-get install -y --no-install-recommends \
    libvips42t64 \
    libheif-plugin-aomenc \
    libheif-plugin-aomdec; \
  rm -rf /var/lib/apt/lists/*

RUN set -eux; \
  curl -fsSL -o /app/webp-server "https://github.com/webp-sh/webp_server_go/releases/download/${VERSION}/webp-server-linux-${TARGETARCH}"; \
  chmod 0755 /app/webp-server; \
  chown -R apps:apps /app; \
  mkdir -p /opt/pics /usr/share/licenses/webp-server; \
  chown apps:apps /opt/pics; \
  curl -fsSL -o /usr/share/licenses/webp-server/LICENSE "https://raw.githubusercontent.com/webp-sh/webp_server_go/${VERSION}/LICENSE"

USER apps
COPY --chmod=0755 . /

EXPOSE 3333

VOLUME /config

WORKDIR /config
