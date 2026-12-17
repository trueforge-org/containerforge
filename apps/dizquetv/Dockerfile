FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
USER root

ENV \
  HOME=/config \
  NPM_CONFIG_CACHE=/tmp/npm \
  PORT=8000 \
  DATABASE=/config/.dizquetv

RUN echo "*** Installing ffmpeg ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends ffmpeg=7:8.0.1-3ubuntu2 && \
  rm -rf /var/lib/apt/lists/*

# Built from source on the base image Node; upstream publishes no npm package and only a Node 12 nexe binary (x64)
RUN echo "*** Installing dizqueTV ${VERSION} ***" && \
  mkdir -p /app/dizquetv && \
  curl -fsSL -o /tmp/dizquetv.tar.gz \
    "https://github.com/vexorian/dizquetv/archive/refs/tags/${VERSION}.tar.gz" && \
  tar xzf /tmp/dizquetv.tar.gz -C /app/dizquetv --strip-components=1 && \
  cd /app/dizquetv && \
  npm install --no-audit --no-fund && \
  npm run build && \
  npm prune --omit=dev && \
  install -d /usr/share/licenses/dizquetv && \
  cp /app/dizquetv/LICENSE /usr/share/licenses/dizquetv/ && \
  echo "*** Cleaning Up ***" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -rf /tmp/dizquetv.tar.gz /tmp/npm

USER apps
COPY --chmod=0755 . /

WORKDIR /config

EXPOSE 8000

VOLUME /config
