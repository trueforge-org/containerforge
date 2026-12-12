FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

# set version label
ARG VERSION
USER root

ENV HOME=/tmp \
    npm_config_cache=/tmp/npm

RUN \
  echo "**** install build packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    git \
    python3 \
    python-is-python3 && \
  echo "**** install cloud9 ****" && \
  mkdir -p /app/cloud9 && \
  curl -fL -o /tmp/c9.tar.gz \
    "https://github.com/c9/core/archive/${VERSION}.tar.gz" && \
  tar xf /tmp/c9.tar.gz -C /app/cloud9 --strip-components=1 && \
  cd /app/cloud9 && \
  cp -a node_modules /tmp/c9-vendored && \
  npm install --omit=dev && \
  cp -an /tmp/c9-vendored/. node_modules/ && \
  test -f node_modules/amd-loader/amd-loader.js && \
  echo "**** cleanup ****" && \
  npm cache clean --force && \
  apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false \
    build-essential && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/*

# add local files
COPY --chmod=0755 . /

USER apps

# ports and volumes
EXPOSE 8000
VOLUME /config

WORKDIR /config
