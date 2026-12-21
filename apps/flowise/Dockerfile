
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

# set version label
ARG VERSION
ARG TARGETARCH
# Flowise depends on better-sqlite3, which has no prebuilt binary for Node 26
# (the ubuntu base ships Node 26.15.0). Node 24 is required for native module
# compatibility, so we install Node 24 on top of the base.
ARG NODE_VERSION=24.9.0
USER root

ENV NPM_CONFIG_CACHE=/tmp/npm-cache \
    PUPPETEER_SKIP_DOWNLOAD=true

# Install build tools for native npm modules. better-sqlite3 compiles via node-gyp,
# which needs make, g++ and python3 at build time.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        python3 && \
    rm -rf /var/lib/apt/lists/*

# Install Node 24, replacing the base's Node 26 which is incompatible with better-sqlite3.
RUN \
  echo "**** install node ${NODE_VERSION} ****" && \
  case "${TARGETARCH}" in \
    amd64) NODE_ARCH=x64 ;; \
    arm64) NODE_ARCH=arm64 ;; \
    *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/node.tar.xz \
    "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${NODE_ARCH}.tar.xz" && \
  tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1 --no-same-owner && \
  rm -f /tmp/node.tar.xz && \
  node --version && \
  npm --version

RUN \
  echo "**** install flowise ****" && \
  mkdir -p /app/flowise && \
  npm install --prefix /app/flowise flowise@${VERSION} && \
  echo "**** cleanup ****" && \
  npm cache clean --force && \
  chown -R root:root /app/flowise && \
  chmod -R 755 /app/flowise && \
  rm -rf /tmp/* /root/.cache /var/lib/apt/lists/*

# add local files (start.sh)
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 3000
VOLUME /config
