FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV GPODDER_HOME=/config \
    GPODDER_DOWNLOAD_DIR=/downloads

RUN \
  echo "**** install runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ffmpeg \
    pkg-config \
    libcairo2-dev \
    libdbus-1-dev \
    libgirepository-2.0-dev \
    libglib2.0-dev && \
  echo "**** install gpodder ${VERSION} ****" && \
  mkdir -p /tmp/gpodder-src && \
  curl -fL -o \
    /tmp/gpodder.tar.gz \
    "https://github.com/gpodder/gpodder/archive/refs/tags/${VERSION}.tar.gz" && \
  tar xf \
    /tmp/gpodder.tar.gz -C \
    /tmp/gpodder-src --strip-components=1 && \
  PIP_CACHE_DIR=/tmp/pip /app/venv/bin/pip install --no-cache-dir /tmp/gpodder-src requests mutagen html5lib && \
  echo "**** cleanup ****" && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    $HOME/.cache \
    /var/lib/apt/lists/*

# add local files
USER apps
COPY --chmod=0755 . /

# volumes
VOLUME /config
VOLUME /downloads

WORKDIR /config
