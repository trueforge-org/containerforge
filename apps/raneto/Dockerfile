FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV PORT=3000

RUN \
  echo "**** install build packages ****" && \
  apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libsass-dev \
    npm && \
  echo "**** install runtime packages ****" && \
  apt-get update && apt-get install -y --no-install-recommends \
    nodejs && \
  echo "**** install raneto ****" && \
  mkdir -p \
    /app/raneto && \
  (curl -fL -o \
    /tmp/raneto-src.tar.gz \
    "https://github.com/ryanlelek/Raneto/archive/refs/tags/${VERSION}.tar.gz" || curl -fL -o \
    /tmp/raneto-src.tar.gz \
    "https://github.com/ryanlelek/Raneto/archive/refs/tags/v${VERSION}.tar.gz") && \
  tar xf \
    /tmp/raneto-src.tar.gz -C \
    /app/raneto --strip-components=1 && \
  echo "**** install raneto node dev modules and build ****" && \
  cd /app/raneto && \
  sed -i \
    's/upgradeInsecureRequests: \[\]/upgradeInsecureRequests: null/g' \
    app/index.js && \
  npm install --omit=dev && \
  rm -rf /app/raneto/{content,config,sessions} && \
  mkdir -p /config/{content,config,sessions} && \
  chown -R apps:apps /config && \
  ln -s /config/content /app/raneto/content && \
  ln -s /config/config /app/raneto/config && \
  ln -s /config/sessions /app/raneto/sessions && \
  echo "**** cleanup ****" && \
  apt-get autoremove -y && \
  rm -rf \
    $HOME/.npm \
    /tmp/*

# copy local files
USER apps
COPY --chmod=0755 . /


# ports and volumes
EXPOSE 3000

VOLUME /config

WORKDIR /config
