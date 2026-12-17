FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV NODE_ENV=production \
    NPM_CONFIG_CACHE=/tmp/npm-cache

RUN \
  echo "**** install build packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential && \
  echo "**** install flame ****" && \
  mkdir -p /app/flame && \
  curl -fL -o \
    /tmp/flame.tar.gz \
    "https://github.com/pawelmalak/flame/archive/refs/tags/v${VERSION}.tar.gz" && \
  tar xzf \
    /tmp/flame.tar.gz -C \
    /app/flame --strip-components=1 && \
  cd /app/flame && \
  npm install --omit=dev && \
  find node_modules -path '*/buffer-equal-constant-time/index.js' \
    -exec sed -i "s/require('buffer').SlowBuffer;/(require('buffer').SlowBuffer || require('buffer').Buffer);/" {} + && \
  cd /app/flame/client && \
  npm install && \
  npm run build && \
  cd /app/flame && \
  mkdir -p public && \
  mv client/build/* public/ && \
  ln -sf /tmp/flame.css /app/flame/public/flame.css && \
  rm -rf client && \
  ln -s /config/data /app/flame/data && \
  echo "**** cleanup ****" && \
  apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false \
    build-essential && \
  apt-get autoremove -y && \
  apt-get clean && \
  npm cache clean --force && \
  rm -rf \
    /tmp/* \
    $HOME/.cache \
    /var/lib/apt/lists/*

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 5005
VOLUME /config
