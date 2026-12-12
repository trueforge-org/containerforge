
# build stage: the server image is built from the source tarball (the release assets are desktop builds only)
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573 AS build

ARG VERSION
USER root

# the base ships Node 26.x (NODE_VERSION in apps/ubuntu/docker-bake.hcl). Upstream declares engines node >=18.12.1 for server and collector, so stop the build only below major 18.
RUN \
  echo "**** check runtime versions ****" && \
  node --version | grep -qE '^v(1[89]|[2-9][0-9])\.' && \
  python3 --version

# UNVERIFIED: whether python already ships build-essential and python3-dev. Remove these if it does.
# yarn is not installed here: the base already provides it at /usr/local/bin/yarn (apps/ubuntu), and a global npm install collides with it (EEXIST).
RUN \
  echo "**** install build packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    python3-dev && \
  rm -rf /var/lib/apt/lists/*

# no checksum is published for the source archive (UNVERIFIED), so the download is pinned by tag only
RUN \
  echo "**** fetch source ****" && \
  mkdir -p /build && \
  curl -fsSL -o /tmp/anything-llm.tar.gz \
    "https://github.com/Mintplex-Labs/anything-llm/archive/refs/tags/v${VERSION}.tar.gz" && \
  tar xzf /tmp/anything-llm.tar.gz -C /build --strip-components=1 && \
  rm -f /tmp/anything-llm.tar.gz

# caches go to /tmp, never into the image
ENV \
  YARN_CACHE_FOLDER=/tmp/yarn \
  npm_config_cache=/tmp/npm

RUN \
  echo "**** build frontend ****" && \
  cd /build/frontend && \
  yarn install && \
  yarn build && \
  echo "**** build server ****" && \
  cd /build/server && \
  yarn install --production && \
  ./node_modules/.bin/prisma generate --schema=./prisma/schema.prisma && \
  echo "**** build collector ****" && \
  cd /build/collector && \
  yarn install --production && \
  echo "**** place frontend and env template ****" && \
  mkdir -p /build/server/public && \
  cp -R /build/frontend/dist/. /build/server/public/ && \
  cp /build/docker/.env.example /build/server/.env && \
  echo "**** cleanup ****" && \
  rm -rf /build/frontend /tmp/yarn /tmp/npm

# jsonwebtoken 9 -> jws 3 -> jwa 1 loads buffer-equal-constant-time 1.0.1 at import time, and that module reads
# buffer.SlowBuffer, which the Node 26 base no longer has. Swap in the same bufferEq export without that read.
RUN <<EOF
echo "**** replace buffer-equal-constant-time ****"
cat > /build/server/node_modules/buffer-equal-constant-time/index.js <<'JS'
'use strict';
var Buffer = require('buffer').Buffer;

module.exports = bufferEq;

function bufferEq(a, b) {
  if (!Buffer.isBuffer(a) || !Buffer.isBuffer(b)) {
    return false;
  }
  if (a.length !== b.length) {
    return false;
  }
  var c = 0;
  for (var i = 0; i < a.length; i++) {
    c |= a[i] ^ b[i];
  }
  return c === 0;
}

bufferEq.install = function () {};
bufferEq.restore = function () {};
JS
node -e "const e=require('/build/server/node_modules/buffer-equal-constant-time'); if(!e(Buffer.from('ab'),Buffer.from('ab'))||e(Buffer.from('ab'),Buffer.from('ac'))) process.exit(1)"
EOF
# UNVERIFIED: Chromium for PDF and web-scrape features. The upstream arm64 path downloads a patched build; the amd64 path is not read yet. Not included here.

# runtime stage
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

# environment settings
ENV \
  NODE_ENV=production \
  ANYTHING_LLM_RUNTIME=docker \
  HOME=/config \
  STORAGE_DIR=/config/storage \
  SERVER_PORT=3001 \
  npm_config_cache=/tmp/npm \
  XDG_CACHE_HOME=/tmp

USER root

COPY --from=build /build/server /app/server
COPY --from=build /build/collector /app/collector

# /app is read-only at runtime, so the writable data is linked to /config at build time
# UNVERIFIED: these directories may ship in the source tree. The rm -rf assumes they can be replaced.
RUN \
  echo "**** link writable data to /config ****" && \
  rm -rf /app/server/storage /app/collector/hotdir /app/collector/outputs && \
  ln -s /config/storage /app/server/storage && \
  ln -s /config/hotdir /app/collector/hotdir && \
  ln -s /config/outputs /app/collector/outputs && \
  chmod -R 755 /app

USER apps
COPY --chmod=0755 . /


# UNVERIFIED: the upstream HEALTHCHECK (docker-healthcheck.sh) is not ported yet.
EXPOSE 3001

VOLUME /config

WORKDIR /config
