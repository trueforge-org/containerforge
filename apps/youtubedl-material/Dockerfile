FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  XDG_CACHE_HOME=/tmp \
  npm_config_cache=/tmp/npm \
  NO_UPDATE_NOTIFIER=true \
  PATH="/app/venv/bin:${PATH}"

RUN \
  echo "**** install runtime packages ****" && \
  apt-get update && \
  # UNVERIFIED: check which of these the python base already provides before keeping them.
  apt-get install -y --no-install-recommends \
    atomicparsley \
    ffmpeg \
    unzip && \
  echo "**** fetch youtubedl-material ****" && \
  curl -fL -o \
    /tmp/ytdl.zip \
    "https://github.com/Tzahi12345/YoutubeDL-Material/releases/download/v${VERSION}/youtubedl-material-v${VERSION}.zip" && \
  # TODO: the release publishes no checksum; compute the sha256 of this zip at first build and verify it here.
  mkdir -p \
    /tmp/ytdl \
    /app && \
  unzip -q \
    /tmp/ytdl.zip -d \
    /tmp/ytdl && \
  # The release zip wraps everything in a single youtubedl-material/ directory.
  cp -a \
    /tmp/ytdl/youtubedl-material/. \
    /app/ && \
  echo "**** install python packages (yt-dlp, pycryptodomex) ****" && \
  python3 -m venv /app/venv && \
  /app/venv/bin/pip install -U --no-cache-dir \
    pip \
    wheel && \
  /app/venv/bin/pip install -U --no-cache-dir \
    yt-dlp \
    pycryptodomex && \
  echo "**** install node dependencies ****" && \
  cd /app && \
  npm install --omit=dev --ignore-scripts && \
  echo "**** link youtube-dl bin dir into /config (its updater writes there; /app is read-only; targets are created in start.sh) ****" && \
  rm -rf /app/node_modules/youtube-dl/bin && \
  ln -s /config/ytdl-bin /app/node_modules/youtube-dl/bin && \
  echo "**** replace buffer-equal-constant-time (jwa dependency; reads buffer.SlowBuffer, removed in Node 26) ****" && \
  echo "module.exports = (a, b) => Buffer.isBuffer(a) && Buffer.isBuffer(b) && a.length === b.length && require('crypto').timingSafeEqual(a, b);" > /app/node_modules/buffer-equal-constant-time/index.js && \
  echo "**** link data paths into /config (targets are created in start.sh) ****" && \
  for d in appdata users subscriptions audio video; do \
    rm -rf /app/$d && \
    ln -s /config/$d /app/$d; \
  done && \
  echo "**** cleanup ****" && \
  npm cache clean --force && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    $HOME/.cache \
    /var/lib/apt/lists/*

# copy local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 17442
VOLUME /config

WORKDIR /config
