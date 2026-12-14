FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV NPM_CONFIG_CACHE=/tmp/npm-cache \
    PUPPETEER_SKIP_DOWNLOAD=true \
    PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium

RUN \
  echo "**** install build packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    python3 && \
  echo "**** install flowise ****" && \
  mkdir -p /app/flowise && \
  echo '{"name":"flowise-app","private":true,"overrides":{"better-sqlite3":"^13.2.0"}}' > /app/flowise/package.json && \
  CXXFLAGS="-std=c++20" npm install --prefix /app/flowise flowise@${VERSION} && \
  echo "**** cleanup ****" && \
  npm cache clean --force && \
  apt-get install -y --no-install-recommends libatomic1 && \
  apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false \
    build-essential \
    python3 && \
  apt-get clean && \
  chown -R root:root /app/flowise && \
  chmod -R 755 /app/flowise && \
  rm -rf /tmp/* /root/.cache /var/lib/apt/lists/*

# add local files (start.sh)
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 3000
VOLUME /config
