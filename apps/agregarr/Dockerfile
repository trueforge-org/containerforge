
# Build stage: upstream release has no binary assets, so the tag archive is built from source.
# Node is pinned to 20.19.5 (upstream's build runtime). The distro nodejs package is Node 26, which breaks
# next's bundled jsonwebtoken during "Collecting page data" (Buffer.SlowBuffer removed).
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573 AS build
ARG VERSION
ARG COMMIT_TAG
ARG TARGETARCH
USER root
ENV HOME=/tmp
# UNVERIFIED: Ubuntu package names for the native module deps (upstream uses Alpine apk names).
RUN echo "*** Installing build dependencies ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    curl \
    xz-utils \
    python3 \
    libcairo2-dev \
    libpango1.0-dev \
    libjpeg-dev \
    libgif-dev \
    libpixman-1-dev && \
  rm -rf /var/lib/apt/lists/*

RUN echo "*** Installing Node 20.19.5 ***" && \
  case "${TARGETARCH}" in \
    amd64) NODE_ARCH=x64; NODE_SHA256=315046739a513a70e03a4a55a8afda8cf979f30852e576075c340084e3f8ac0f ;; \
    arm64) NODE_ARCH=arm64; NODE_SHA256=d462267863ae8ee556039ebdf559055a8ec562c633889ef1403f3adb449ba1dd ;; \
    *) echo "unsupported arch: ${TARGETARCH}" && exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/node.tar.xz "https://nodejs.org/dist/v20.19.5/node-v20.19.5-linux-${NODE_ARCH}.tar.xz" && \
  echo "${NODE_SHA256}  /tmp/node.tar.xz" | sha256sum -c - && \
  tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1 --no-same-owner && \
  rm /tmp/node.tar.xz && \
  node --version && \
  npm --version

RUN echo "*** Fetching Agregarr source ***" && \
  curl -fL -o /tmp/agregarr.tar.gz \
    "https://github.com/agregarr/agregarr/archive/refs/tags/v${VERSION}.tar.gz" && \
  mkdir -p /tmp/src && \
  tar xzf /tmp/agregarr.tar.gz -C /tmp/src --strip-components=1 && \
  rm /tmp/agregarr.tar.gz

WORKDIR /tmp/src
# Yarn release is taken from the repo's packageManager field via corepack (UNVERIFIED for this tag).
RUN echo "*** Building Agregarr ***" && \
  npm install -g --force corepack@0.34.7 && \
  corepack enable && \
  CYPRESS_INSTALL_BINARY=0 yarn install --frozen-lockfile --network-timeout 1000000 && \
  yarn build && \
  yarn install --production --ignore-scripts --prefer-offline && \
  rm -rf src server .next/cache && \
  mkdir -p config && touch config/DOCKER && \
  printf '{"commitTag":"%s"}\n' "${COMMIT_TAG}" > committag.json && \
  rm -rf /tmp/.cache /tmp/.yarn

FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

USER root

# UNVERIFIED: Chromium on Ubuntu is distributed differently (snap-based); a working browser package must be confirmed.
# UNVERIFIED: ffmpeg, tini, fontconfig, tzdata and font package names on Ubuntu 26.04.
# Base packages already present in python must not be re-installed (check first).
RUN echo "*** Installing runtime dependencies ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ca-certificates \
    chromium \
    ffmpeg \
    fontconfig \
    fonts-dejavu-core \
    fonts-freefont-ttf \
    fonts-noto-color-emoji \
    libcairo2 \
    libgif7 \
    libjpeg-turbo8 \
    libpango-1.0-0 \
    libpixman-1-0 \
    tini \
    tzdata && \
  rm -rf /var/lib/apt/lists/*

# TODO (not in this draft): the upstream Dockerfile downloads about 30 Google Fonts TTFs plus FiraCode v6.2
# into /usr/share/fonts/truetype/poster-fonts. Port that block from the upstream blob at 4a101503a89ebfbb3d8ba63445f87053b11b991a
# with pinned URLs and checksums (UNVERIFIED pinning). Run `fc-cache -fv` after.

# TODO (not in this draft): Deno is required by yt-dlp (upstream installs deno@edge from Alpine). No Ubuntu
# equivalent is confirmed; choose the Ubuntu package or a pinned official release binary with checksum.

# TODO (not in this draft): yt-dlp must be pinned to a release version and checksum (upstream uses unpinned `latest`).
# Not resolved in this draft, so do not ship a `latest` download.

COPY --from=build /usr/local/bin/node /usr/local/bin/node
COPY --from=build /tmp/src /app

# Custom fonts and the DOCKER marker live under /config at runtime; /app/config is a symlink to it.
RUN rm -rf /app/config && \
  ln -s /config /app/config && \
  printf '<?xml version="1.0"?>\n<!DOCTYPE fontconfig SYSTEM "fonts.dtd">\n<fontconfig>\n  <dir>/config/fonts</dir>\n</fontconfig>\n' \
    > /etc/fonts/conf.d/99-agregarr-custom-fonts.conf && \
  chown -R apps:apps /app && \
  chmod -R 755 /app

ENV \
  NODE_ENV=production \
  HOME=/config \
  PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 \
  PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH=/usr/bin/chromium

USER apps
COPY --chmod=0755 . /

EXPOSE 7171

VOLUME /config

WORKDIR /app
