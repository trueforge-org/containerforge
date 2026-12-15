FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION
USER root

# The UI pins node-sass 6, which does not build on the base image Node (v26). The UI build runs on a Node 16 copy in /tmp.
# node-gyp 8 needs distutils, which Python 3.12+ no longer ships, so node-gyp is overridden to ^10 in both package trees.
# UNVERIFIED: the git+https dependency (bittrex-signalr-client) and the native sqlite3 build are not tested.
ENV HOME=/tmp NPM_CONFIG_CACHE=/tmp/npm-cache

RUN echo "*** Fetching source and installing dependencies ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends build-essential git python3 python3-setuptools sqlite3 && \
  mkdir -p /app/crypto-exchanges-gateway && \
  curl -fsSL "https://github.com/aloysius-pgast/crypto-exchanges-gateway/archive/refs/tags/${VERSION}.tar.gz" \
    | tar xz -C /app/crypto-exchanges-gateway --strip-components=1 && \
  cd /app/crypto-exchanges-gateway && \
  npm pkg set overrides.node-gyp=^10 && \
  npm install && \
  NODE16_ARCH=$(dpkg --print-architecture | sed 's/amd64/x64/') && \
  curl -fsSL -o /tmp/SHASUMS256.txt "https://nodejs.org/dist/latest-v16.x/SHASUMS256.txt" && \
  NODE16_FILE=$(grep -o "node-v[0-9.]*-linux-${NODE16_ARCH}\.tar\.xz" /tmp/SHASUMS256.txt | sort -V | tail -n1) && \
  curl -fsSL -o "/tmp/${NODE16_FILE}" "https://nodejs.org/dist/latest-v16.x/${NODE16_FILE}" && \
  (cd /tmp && grep " ${NODE16_FILE}\$" SHASUMS256.txt | sha256sum -c -) && \
  mkdir -p /tmp/node16 && \
  tar -xJf "/tmp/${NODE16_FILE}" -C /tmp/node16 --strip-components=1 && \
  rm -f "/tmp/${NODE16_FILE}" && \
  (cd ui && export PATH="/tmp/node16/bin:${PATH}" npm_config_nodedir=/tmp/node16 && npm pkg set overrides.node-gyp=^10 && npm install && npm run build && rm -rf node_modules) && \
  npm prune --omit=dev && \
  cp docker/config.docker.json config/config.json && \
  apt-get purge -y --auto-remove build-essential && \
  rm -rf /var/lib/apt/lists/* /tmp/*

RUN cd /app/crypto-exchanges-gateway && \
  rm -rf storage/db custom_config ssl && \
  mkdir -p storage && \
  ln -s /config/storage/db storage/db && \
  ln -s /config/custom_config custom_config && \
  ln -s /config/ssl ssl && \
  chown -R apps:apps /app/crypto-exchanges-gateway && \
  chmod -R 755 /app/crypto-exchanges-gateway

USER apps
COPY --chmod=0755 . /

ENV HOME=/config

EXPOSE 8000 8001

VOLUME /config

WORKDIR /config
