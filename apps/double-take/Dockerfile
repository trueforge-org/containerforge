# Double Take (skrashevich fork) is a Node API plus a Vue frontend. The fork has no Go recognizer
# (face detection is done by external detectors), so there is no Go or dlib build here.
# Upstream pins Node 18; the API is built on the same ContainerForge base it runs on so that
# native modules (better-sqlite3, canvas) match the runtime Node ABI.

# Stage 1: API with native modules.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS api

ARG VERSION
USER root
ENV npm_config_cache=/tmp/npm

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      build-essential python3 \
      libpixman-1-dev libcairo2-dev libpango1.0-dev libjpeg-dev libgif-dev librsvg2-dev && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /double-take && \
    curl -fsSL -o /tmp/src.tgz "https://github.com/skrashevich/double-take/archive/refs/tags/v${VERSION}.tar.gz" && \
    tar xzf /tmp/src.tgz -C /double-take --strip-components=1 && \
    rm -f /tmp/src.tgz

WORKDIR /double-take/api
# canvas 2.x (nan based) does not compile against current Node, canvas 3.x uses N-API.
# jsdom's optional canvas peer range still says ^2, hence --legacy-peer-deps.
# The lockfile pins better-sqlite3 9.3.0, whose sources do not compile against the V8 headers of
# current Node (they need C++20), so install a release that supports it.
# buffer-equal-constant-time (via jsonwebtoken/jwa) reads require('buffer').SlowBuffer, which was
# removed in Node 26 and crashes at startup, so fall back to Buffer there.
RUN sed -i 's|"canvas": "^2.11.2"|"canvas": "^3.1.0"|' package.json && \
    npm install --omit=dev --legacy-peer-deps better-sqlite3@13.2.0 && \
    sed -i "s|^var SlowBuffer = require('buffer').SlowBuffer;|var SlowBuffer = require('buffer').SlowBuffer \|\| Buffer;|" \
      node_modules/buffer-equal-constant-time/index.js && \
    grep -q 'SlowBuffer || Buffer' node_modules/buffer-equal-constant-time/index.js && \
    npm cache clean --force && \
    rm -rf /tmp/npm

# Stage 2: frontend (Vue). Upstream builds it with bun.
FROM oven/bun@sha256:3aa040e5445efa09d75bb428a64ba50db13e2b3ac9b6b0c7f145615f62b2ee18 AS frontend

ARG VERSION
RUN mkdir -p /src && \
    apt-get update && apt-get install -y --no-install-recommends curl ca-certificates && \
    curl -fsSL -o /tmp/src.tgz "https://github.com/skrashevich/double-take/archive/refs/tags/v${VERSION}.tar.gz" && \
    tar xzf /tmp/src.tgz -C /src --strip-components=1 && \
    rm -f /tmp/src.tgz
WORKDIR /src/frontend
# Upstream bun.lockb is stale (ace-builds 1.32.3 in lockfile, 1.32.5 in package.json), so --frozen-lockfile fails.
RUN bun install && bun run -b build

# Final runtime stage.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# Runtime libraries for canvas.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      libcairo2 libpango-1.0-0 libpangocairo-1.0-0 libpixman-1-0 libjpeg-turbo8 libgif7 librsvg2-2 && \
    rm -rf /var/lib/apt/lists/*

ENV NODE_ENV=production \
    CONFIG_PATH=/config/storage/config

COPY --from=api /double-take/api /double-take/api
# The API serves ./frontend relative to its working directory (/double-take).
COPY --from=frontend /src/frontend/dist /double-take/frontend

# Upstream creates /.storage and links it into the app root. Keep that link, but
# point it at the persistent volume so nothing writes outside /config.
RUN ln -s /config/storage /double-take/.storage && \
    rm -rf /tmp/* /var/lib/apt/lists/*

USER apps
COPY --chmod=0755 . /

EXPOSE 3000

VOLUME /config
WORKDIR /double-take
