FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9 AS build

# build variables
ARG VERSION
USER root

COPY --from=oven/bun:1.5.0@sha256:01967713f1169462f5d7a800801b3371a1061262bb44b9425a9049cee5d8eed8 /usr/local/bin/bun /usr/local/bin/bun

ENV BUN_INSTALL_CACHE_DIR=/tmp/bun-cache

RUN \
  echo "**** fetch source code ****" && \
  mkdir -p /tmp/src && \
  curl -fL \
    "https://github.com/fredrikburmester/streamystats/archive/refs/tags/${VERSION}.tar.gz" | tar xz -C \
    /tmp/src --strip-components=1 && \
  echo "**** compile job server ****" && \
  cd /tmp/src && \
  bun install --frozen-lockfile && \
  cd packages/database && \
  bun run build && \
  bun build ./src/migrate-entrypoint.ts --compile --minify --outfile migrate-bin && \
  cd /tmp/src/apps/job-server && \
  bun add geoip-lite@2.0.3 && \
  bun build ./src/index.ts --compile --minify --outfile server && \
  echo "**** stage runtime files ****" && \
  mkdir -p \
    /out/node_modules/.bun/geoip-lite@2.0.3/node_modules/geoip-lite && \
  cp /tmp/src/packages/database/migrate-bin /out/ && \
  cp -r /tmp/src/packages/database/drizzle /out/ && \
  cp /tmp/src/apps/job-server/server /out/ && \
  cp -r \
    /tmp/src/node_modules/.bun/geoip-lite@2.0.3/node_modules/geoip-lite/data \
    /out/node_modules/.bun/geoip-lite@2.0.3/node_modules/geoip-lite/ && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/bun-cache \
    /tmp/src \
    /var/lib/apt/lists/*

############## runtime stage ##############
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

# set version label
ARG VERSION
USER root

COPY --from=build --chmod=0755 /out/ /app/streamystats-job-server/

ENV NODE_ENV=production \
    PORT=3005 \
    HOST=0.0.0.0 \
    HOME=/config

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 3005
VOLUME ["/config"]

WORKDIR /app/streamystats-job-server
