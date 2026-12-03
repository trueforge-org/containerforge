FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:f01a4295f711d7b14378bedf91fc81b83835ba063493140e22fd08b030ce634a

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

# Upstream publishes no checksum, so the SHA-256 values below were computed from the 3.10.00 zips. Update them with VERSION.
RUN \
  echo "*** Installing Tdarr Node ${VERSION} ***" && \
  case "${TARGETARCH}" in \
    amd64) TDARR_ARCH=linux_x64; TDARR_SHA256=65b1eb28362b094810dacf40c05d42c506d311f3bcc3f137c27672a156671746 ;; \
    arm64) TDARR_ARCH=linux_arm64; TDARR_SHA256=5fb54f4a5c317a4b0c3fea520d17039d1d29176b553afd202c0d575128951e8f ;; \
    *) echo "tdarr-node: unsupported architecture ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fL -o /tmp/Tdarr_Node.zip \
    "https://storage.tdarr.io/versions/${VERSION}/${TDARR_ARCH}/Tdarr_Node.zip" && \
  echo "${TDARR_SHA256}  /tmp/Tdarr_Node.zip" | sha256sum -c - && \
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
