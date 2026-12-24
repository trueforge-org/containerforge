
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV BUDGE_DATABASE=/config/budge.db \
    S6_STAGE2_HOOK="/init-hook"

RUN \
  echo "**** install build packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    python3-dev \
    python3 \
    python-is-python3 && \
  echo "**** install runtime packages ****" && \
  apt-get install -y --no-install-recommends \
    nginx \
    sqlite3 && \
  echo "**** pin npm to v10 (npm v11 omits optional peer deps required by budge) ****" && \
  npm install -g npm@10 && \
  echo "**** install budge ****" && \
  mkdir -p /app/www/public && \
  (curl -fL -o \
    /tmp/budge.tar.gz \
    "https://github.com/linuxserver/budge/archive/refs/tags/${VERSION}.tar.gz" || curl -fL -o \
    /tmp/budge.tar.gz \
    "https://github.com/linuxserver/budge/archive/refs/tags/v${VERSION}.tar.gz") && \
  tar xf \
    /tmp/budge.tar.gz -C \
    /app/www/public/ --strip-components=1 && \
  echo "**** install backend ****" && \
  cd /app/www/public/backend && \
  echo "**** bump bcrypt to v6 (v5 ships node-addon-api incompatible with Node 24, breaks arm64 source build) ****" && \
  npm pkg set "dependencies.bcrypt=^6.0.0" && \
  echo "**** pin jwa to 1.4.2 (it compares token signatures with crypto.timingSafeEqual, 1.4.1 needs SlowBuffer, which Node 26 removed) ****" && \
  npm pkg set "overrides.jwa=1.4.2" && \
  npm install && \
  npm run build && \
  npm prune --omit=dev && \
  node -e "require('jsonwebtoken')" && \
  echo "**** install ynab importer ****" && \
  cd /app/www/public/ynab && \
  npm install && \
  echo "**** install frontend ****" && \
  cd /app/www/public/frontend && \
  npm install && \
  npm run build && \
  npm prune --omit=dev && \
  echo "**** cleanup ****" && \
  npm cache clean --force && \
  apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false \
    build-essential python3-dev && \
  apt-get autoremove -y && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    $HOME/.cache \
    /var/lib/apt/lists/*

# add local files
USER apps
COPY --chmod=0755 . /


# ports and volumes
EXPOSE 5000
VOLUME /config

WORKDIR /config
