ARG VERSION
# n8n 3 is not published on npm. The app files come from the upstream image, which is built for musl.
# The native modules are compiled again here, for the Node version and the glibc of the base image.
FROM docker.io/n8nio/n8n:${VERSION} AS upstream

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS build

ARG VERSION
ARG TARGETARCH
USER root
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV npm_config_cache=/tmp/npm-cache \
    HOME=/tmp/home

COPY --from=upstream /usr/local/lib/node_modules/n8n /app/n8n

RUN \
  echo "**** install librdkafka ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends librdkafka-dev && \
  mkdir -p /tmp/home && \
  echo "**** compile the native modules ****" && \
  cd /app/n8n/node_modules && \
  for module in .pnpm/isolated-vm@*/node_modules/isolated-vm .pnpm/sqlite3@*/node_modules/sqlite3 .pnpm/@confluentinc+kafka-javascript@*/node_modules/@confluentinc/kafka-javascript; do \
    (cd "${module}" && rm -rf build prebuilds && BUILD_LIBRDKAFKA=0 npx --yes node-gyp rebuild --release -j 4) || exit 1; \
  done && \
  echo "**** replace the prebuilt musl modules ****" && \
  case "${TARGETARCH}" in \
    amd64) NODE_ARCH=x64 ;; \
    arm64) NODE_ARCH=arm64 ;; \
    *) echo "unsupported arch: ${TARGETARCH}" && exit 1 ;; \
  esac && \
  for module in @napi-rs/canvas @napi-rs/image; do \
    version="$(node -p "require('./${module}-linux-${NODE_ARCH}-musl/package.json').version")" && \
    rm -rf "${module}"-linux-*-musl && \
    mkdir -p "${module}-linux-${NODE_ARCH}-gnu" && \
    curl -fsSL "https://registry.npmjs.org/${module}-linux-${NODE_ARCH}-gnu/-/${module#*/}-linux-${NODE_ARCH}-gnu-${version}.tgz" | \
      tar xz -C "${module}-linux-${NODE_ARCH}-gnu" --strip-components=1 || exit 1; \
  done && \
  echo "**** license ****" && \
  curl -fsSL -o /app/n8n/LICENSE.md "https://raw.githubusercontent.com/n8n-io/n8n/n8n%40${VERSION}/LICENSE.md"

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

# set version label
ARG VERSION
USER root

COPY --from=build /app/n8n /app/n8n
COPY --from=build /app/n8n/LICENSE.md /usr/share/licenses/n8n/LICENSE.md

# The kafka native module links the system librdkafka shared libraries at runtime.
RUN \
  apt-get update && \
  apt-get install -y --no-install-recommends librdkafka++1 librdkafka1 && \
  rm -rf /var/lib/apt/lists/*

ENV NODE_ENV=production \
    SHELL=/bin/sh \
    N8N_RELEASE_TYPE=stable \
    N8N_USER_FOLDER=/config \
    XDG_CACHE_HOME=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 5678

VOLUME /config
WORKDIR /config
