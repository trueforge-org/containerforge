# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:f01a4295f711d7b14378bedf91fc81b83835ba063493140e22fd08b030ce634a

ARG VERSION
ARG TARGETARCH
# libicu74 from the Ubuntu 24.04 (noble) archive. The maplibre-gl-native prebuilt is linked against
# libicuuc.so.74, and Ubuntu 26.04 only ships ICU 78. libicu74 installs side by side with it (separate package name).
# sha256 computed from the published .deb files (pool/main/i/icu/libicu74_74.2-1ubuntu3_<arch>.deb).
ARG LIBICU74_SHA256_AMD64=d29c97a21a3e3254731cfac186e4d4e611e5e67d2c9a0430f6acfbd9acaefa2e
ARG LIBICU74_SHA256_ARM64=041df33ab32c57287a62ba141890a82512bf092854be455259c8034ab7ae9fbc
# libpng16 1.6.43 from noble. The maplibre-gl-native prebuilt compares its 1.6.43 headers to the runtime library
# version and aborts on any other version, and Ubuntu 26.04 ships 1.6.57.
ARG LIBPNG_SHA256_AMD64=128d505038cc19dfc218658562ca5917ec242b79e6e2bbfb65ee27f297a53924
ARG LIBPNG_SHA256_ARM64=5c13f372e60f1e183f3c9426dee24a0dbecaaee762d3a12d9cbe6296b40e5801
USER root

ENV NODE_ENV=production

# Node 22 from the Ubuntu archive. The base image also ships Node 26 in /usr/local/bin, which is
# outside the tileserver-gl engines range and has no @maplibre/maplibre-gl-native prebuilt (ABI 147 returns 404).
# maplibre-native publishes prebuilts for ABI 127 (Node 22) and 137 (Node 24) only.
# /usr/bin goes first on PATH so node and npm resolve to the Ubuntu Node 22 install.
ENV PATH=/usr/bin:${PATH}

# Runtime libraries for server-side rendering.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        "nodejs=22.22.1+dfsg+~cs22.19.15-1ubuntu1" \
        "npm=9.2.0~ds3-1" \
        xvfb \
        libglfw3 \
        libuv1 \
        libcairo2 \
        "libwebp7=1.5.0-0.1build1" \
        libpango-1.0-0 \
        libjpeg-turbo8 \
        libgif7 \
        libpng16-16t64 \
        libopengl0 \
        libcurl4 \
        librsvg2-2; \
    rm -rf /var/lib/apt/lists/*

# ICU 74 and libpng 1.6.43 runtimes for the maplibre-gl-native prebuilt.
RUN set -eux; \
    if [ "${TARGETARCH}" = "arm64" ]; then \
        url="https://ports.ubuntu.com/ubuntu-ports/pool/main/i/icu/libicu74_74.2-1ubuntu3_arm64.deb"; \
        sum="${LIBICU74_SHA256_ARM64}"; \
    else \
        url="https://archive.ubuntu.com/ubuntu/pool/main/i/icu/libicu74_74.2-1ubuntu3_amd64.deb"; \
        sum="${LIBICU74_SHA256_AMD64}"; \
    fi; \
    curl -fsSL -o /tmp/libicu74.deb "${url}"; \
    echo "${sum}  /tmp/libicu74.deb" | sha256sum -c -; \
    dpkg -i /tmp/libicu74.deb; \
    rm -f /tmp/libicu74.deb; \
    if [ "${TARGETARCH}" = "arm64" ]; then \
        url="https://ports.ubuntu.com/ubuntu-ports/pool/main/libp/libpng1.6/libpng16-16t64_1.6.43-5build1_arm64.deb"; \
        sum="${LIBPNG_SHA256_ARM64}"; \
    else \
        url="https://archive.ubuntu.com/ubuntu/pool/main/libp/libpng1.6/libpng16-16t64_1.6.43-5build1_amd64.deb"; \
        sum="${LIBPNG_SHA256_AMD64}"; \
    fi; \
    curl -fsSL -o /tmp/libpng.deb "${url}"; \
    echo "${sum}  /tmp/libpng.deb" | sha256sum -c -; \
    dpkg -i --force-downgrade /tmp/libpng.deb; \
    apt-mark hold libpng16-16t64; \
    rm -f /tmp/libpng.deb

# Install the npm package into /app. npm verifies the registry integrity hash on install.
# The canvas prebuilt bundles libpng 1.6.37, which is loaded first and breaks the maplibre-gl-native prebuilt
# (built against libpng 1.6.43). Removing the bundled copy makes both use the system libpng16 (1.6.43, installed above).
# tileserver-gl looks for its styles in its own nested node_modules, but npm hoists tileserver-gl-styles; link it back.
RUN set -eux; \
    mkdir -p /app/tileserver-gl; \
    cd /app/tileserver-gl; \
    npm init -y >/dev/null; \
    npm_config_cache=/tmp/npm npm install --omit=dev --no-audit --no-fund "tileserver-gl@${VERSION}"; \
    rm -f /app/tileserver-gl/node_modules/canvas/build/Release/libpng16.so.16; \
    mkdir -p /app/tileserver-gl/node_modules/tileserver-gl/node_modules; \
    ln -s ../../tileserver-gl-styles /app/tileserver-gl/node_modules/tileserver-gl/node_modules/tileserver-gl-styles; \
    node /app/tileserver-gl/node_modules/tileserver-gl/src/main.js --help >/dev/null; \
    rm -rf /tmp/* /root/.npm; \
    chown -R root:root /app; \
    chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config
WORKDIR /config
