FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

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
