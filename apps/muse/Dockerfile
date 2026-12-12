FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS buildstage

# build variables
ARG VERSION
ARG YT_DLP_VERSION
USER root

# UNVERIFIED: Node in python must be >= 22.12.0 (muse engines); check with node --version at build
RUN \
  echo "**** install build packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    python-is-python3

RUN \
  echo "**** fetch source code ****" && \
  npm install -g --force yarn@1.22.22 && \
  mkdir -p /tmp/src && \
  curl -fL -o /tmp/muse-src.tar.gz \
    "https://github.com/museofficial/muse/archive/refs/tags/${VERSION}.tar.gz" && \
  tar xf /tmp/muse-src.tar.gz -C /tmp/src --strip-components=1 && \
  # @discordjs/opus 0.10.0 fails to compile its bundled libopus on arm64 (celt_neon_intr.c);
  # 0.11.0 ships the fixed arm64 NEON build, so bump it (yarn rewrites only that lock entry).
  sed -i 's|"@discordjs/opus": "^0.10.0"|"@discordjs/opus": "0.11.0"|' /tmp/src/package.json

RUN \
  echo "**** build muse ****" && \
  cd /tmp/src && \
  yarn install --production && \
  mv node_modules /tmp/prod_node_modules && \
  yarn install --frozen-lockfile && \
  yarn prisma generate && \
  yarn build && \
  echo "**** assemble runtime tree ****" && \
  mkdir -p /tmp/out/muse && \
  cp -r dist package.json schema.prisma /tmp/out/muse/ && \
  cp -r /tmp/prod_node_modules /tmp/out/muse/node_modules && \
  cp -r node_modules/.prisma /tmp/out/muse/node_modules/

############## runtime stage ##############
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

# set version label
ARG VERSION
ARG YT_DLP_VERSION
USER root

RUN \
  echo "**** install runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ffmpeg \
    openssl \
    python3-venv \
    tini && \
  echo "**** install yt-dlp ****" && \
  python3 -m venv /opt/yt-dlp && \
  /opt/yt-dlp/bin/pip install --no-cache-dir "yt-dlp[default]${YT_DLP_VERSION:+==${YT_DLP_VERSION}}" && \
  ln -sf /opt/yt-dlp/bin/yt-dlp /usr/local/bin/yt-dlp && \
  echo "**** cleanup ****" && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    $HOME/.cache \
    /var/lib/apt/lists/*

COPY --from=buildstage /tmp/out/muse/ /app/muse/

# UNVERIFIED: ENV_FILE is a file path upstream (default /config); moved to a file inside the /config volume
ENV NODE_ENV=production \
    DATA_DIR=/config \
    ENV_FILE=/config/muse.env \
    MUSE_BUNDLED_YT_DLP_PATH=/opt/yt-dlp/bin/yt-dlp \
    YT_DLP_AUTO_UPDATE=false \
    HOME=/tmp \
    npm_config_cache=/tmp/npm \
    YARN_CACHE_FOLDER=/tmp/yarn

# add local files
USER apps
COPY --chmod=0755 . /


# volumes
VOLUME /config

WORKDIR /app/muse
