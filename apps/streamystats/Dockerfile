FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS build

# build variables
ARG VERSION
USER root

COPY --from=oven/bun:1.5.0@sha256:01967713f1169462f5d7a800801b3371a1061262bb44b9425a9049cee5d8eed8 /usr/local/bin/bun /usr/local/bin/bun

ENV npm_config_cache=/tmp/npm \
    BUN_INSTALL_CACHE_DIR=/tmp/bun-cache

RUN \
  echo "**** fetch source code ****" && \
  mkdir -p /tmp/src && \
  curl -fL \
    "https://github.com/fredrikburmester/streamystats/archive/refs/tags/${VERSION}.tar.gz" | tar xz -C \
    /tmp/src --strip-components=1 && \
  echo "**** install and build ****" && \
  cd /tmp/src && \
  bun install --frozen-lockfile && \
  cd packages/database && \
  bun run build && \
  cd /tmp/src/apps/nextjs-app && \
  NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    NEXT_PUBLIC_VERSION="${VERSION}" \
    bun --bun next build --experimental-build-mode compile && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/bun-cache \
    /tmp/npm \
    /var/lib/apt/lists/*

############## runtime stage ##############
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

# set version label
ARG VERSION
USER root

# copy the standalone Next.js output with the same layout as the upstream runner
COPY --from=build --chmod=0755 /tmp/src/apps/nextjs-app/.next/standalone/ /app/streamystats/
COPY --from=build --chmod=0755 /tmp/src/apps/nextjs-app/.next/static /app/streamystats/apps/nextjs-app/.next/static
COPY --from=build --chmod=0755 /tmp/src/apps/nextjs-app/public /app/streamystats/apps/nextjs-app/public

ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    HOSTNAME=0.0.0.0 \
    PORT=3000 \
    HOME=/config

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 3000
VOLUME ["/config"]

WORKDIR /app/streamystats/apps/nextjs-app
