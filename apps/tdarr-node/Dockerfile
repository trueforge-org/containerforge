FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config \
    inContainer=true

RUN \
  echo "*** Installing runtime dependencies ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ffmpeg \
    libtesseract-dev \
    mkvtoolnix \
    unzip && \
  rm -rf /var/lib/apt/lists/*

# Upstream publishes no checksum, so the download is pinned to VERSION only.
RUN \
  echo "*** Installing Tdarr Node ${VERSION} ***" && \
  case "${TARGETARCH}" in \
    amd64) TDARR_ARCH=linux_x64 ;; \
    arm64) TDARR_ARCH=linux_arm64 ;; \
    *) echo "tdarr-node: unsupported architecture ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fL -o /tmp/Tdarr_Node.zip \
    "https://storage.tdarr.io/versions/${VERSION}/${TDARR_ARCH}/Tdarr_Node.zip" && \
  mkdir -p /app/tdarr-node && \
  unzip -q /tmp/Tdarr_Node.zip -d /app/tdarr-node -x '*.exe' && \
  rm -f /tmp/Tdarr_Node.zip

# Node state goes to /config and the transcode cache to /temp, both writable by apps.
# /app stays read-only at runtime. The node derives its data root from the parent of its install
# folder (/app), so /app/configs and /app/logs are symlinks into /config.
RUN \
  echo "*** Setting up writable paths ***" && \
  mkdir -p /config /temp && \
  ln -s /config/configs /app/configs && \
  ln -s /config/logs /app/logs && \
  chown -R apps:apps /config /temp

USER apps
COPY --chmod=0755 . /

VOLUME /config
VOLUME /temp
