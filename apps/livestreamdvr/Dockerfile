FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS build

ARG VERSION
ARG TARGETARCH
# No upstream checksum is published. The sha256 of the release zip is pinned in docker-bake.hcl.
ARG LIVESTREAMDVR_SHA256
ARG TD_VERSION
USER root

ENV \
  HOME=/tmp \
  YARN_CACHE_FOLDER=/tmp/yarn \
  npm_config_cache=/tmp/npm \
  TMPDIR=/tmp

RUN echo "*** Installing build packages ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    unzip \
    build-essential \
    libxml2-dev \
    libxslt1-dev && \
  rm -rf /var/lib/apt/lists/*

RUN echo "*** Downloading LiveStreamDVR ${VERSION} ***" && \
  curl -fsSL -o \
    /tmp/ldvr.zip \
    "https://github.com/MrBrax/LiveStreamDVR/releases/download/${VERSION}/${VERSION}.zip" && \
  echo "${LIVESTREAMDVR_SHA256}  /tmp/ldvr.zip" | sha256sum -c - && \
  unzip -q /tmp/ldvr.zip -d /tmp/src && \
  rm /tmp/ldvr.zip

# Python dependencies go into the base /app/venv, at build time only.
RUN echo "*** Installing Python dependencies ***" && \
  /app/venv/bin/pip install --no-cache-dir pipenv && \
  cd /tmp/src && \
  /app/venv/bin/pipenv requirements > /tmp/requirements.txt && \
  # the Pipfile.lock pins lxml 5.3.0 and pillow 10.4.0 have no cp315 wheels and fail to build from source on Python 3.15 (lxml C API changes, pillow needs libjpeg headers); use the first releases with cp315 wheels for amd64 and arm64
  # streamlink 7.0.0 requires lxml<6, so it moves to 7.6.0 (lxml<7). vcsi caps pillow below 11, so the lock file, which already lists every package, is installed with --no-deps
  sed -i -E 's/^lxml==[^ ;]+/lxml==6.2.1/; s/^pillow==[^ ;]+/pillow==13.0.0/; s/^streamlink==[^ ;]+/streamlink==7.6.0/' /tmp/requirements.txt && \
  grep -E '^(lxml|pillow|streamlink)==' /tmp/requirements.txt && \
  /app/venv/bin/pip install --no-cache-dir --no-deps -r /tmp/requirements.txt

# TwitchDownloaderCLI, as docker/fetch-tdl.sh does it. No checksum is published in that script.
RUN echo "*** Installing TwitchDownloaderCLI ${TD_VERSION} ***" && \
  case "${TARGETARCH}" in \
    amd64) TD_ARCH=Linux-x64 ;; \
    arm64) TD_ARCH=LinuxArm64 ;; \
    *) echo "unsupported architecture: ${TARGETARCH}" && exit 1 ;; \
  esac && \
  curl -fsSL -o \
    /tmp/tdl.zip \
    "https://github.com/lay295/TwitchDownloader/releases/download/${TD_VERSION}/TwitchDownloaderCLI-${TD_VERSION}-${TD_ARCH}.zip" && \
  unzip -q /tmp/tdl.zip -d /tmp/tdl && \
  install -m 0755 /tmp/tdl/TwitchDownloaderCLI /usr/local/bin/TwitchDownloaderCLI && \
  rm -rf /tmp/tdl /tmp/tdl.zip

# TODO: the ttv-lol Streamlink plugin (docker/fetch-ttv-lol.sh) is not added. It downloads an unpinned "latest" with no checksum.
# TODO: the Node/Yarn builds of server and client-vue are not written yet. Add them once the zip layout is confirmed.

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

USER root

ENV \
  HOME=/config \
  TCD_BIN_DIR=/usr/local/bin \
  TCD_FFMPEG_PATH=/usr/bin/ffmpeg \
  TCD_MEDIAINFO_PATH=/usr/bin/mediainfo \
  TCD_BIN_PATH_PYTHON3=/app/venv/bin/python \
  TCD_NODE_PATH=/usr/local/bin/node \
  TCD_TWITCHDOWNLOADER_PATH=/usr/local/bin/TwitchDownloaderCLI \
  TCD_DOCKER=1 \
  TCD_WEBSOCKET_ENABLED=1 \
  TCD_SERVER_PORT=8080 \
  TCD_PYTHON_ENABLE_PIPENV=0 \
  TMPDIR=/tmp

RUN echo "*** Installing runtime packages ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ffmpeg \
    mediainfo \
    libxml2-16 \
    libxslt1.1 && \
  rm -rf /var/lib/apt/lists/* /tmp/*

COPY --from=build /app/venv /app/venv
COPY --from=build /tmp/src/ /app/livestreamdvr/
COPY --from=build /usr/local/bin/TwitchDownloaderCLI /usr/local/bin/TwitchDownloaderCLI

RUN echo "*** Redirecting data to /config ***" && \
  rm -rf /app/livestreamdvr/data && \
  mkdir -p /app/livestreamdvr/public && \
  ln -s /config/data /app/livestreamdvr/data && \
  echo "*** Setting permissions ***" && \
  chown -R root:root /app && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

WORKDIR /app/livestreamdvr/server

EXPOSE 8080

VOLUME /config
