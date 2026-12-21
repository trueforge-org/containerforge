# Only amd64: the rtorrent build stage below is gated to amd64.
# Ubuntu 26.04 ships rtorrent 0.9.8, not RTORRENT_VERSION, so rtorrent and libtorrent are built from the upstream release tarballs.
# The SHA256 values were computed from the downloaded tarballs (upstream publishes no checksum file).
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS rtorrent-build

ARG RTORRENT_VERSION
ARG TARGETARCH
USER root

RUN echo "*** Building rtorrent ${RTORRENT_VERSION} ***" && \
  [ "${TARGETARCH}" = "amd64" ] || { echo "unsupported arch ${TARGETARCH}"; exit 1; } && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    pkg-config \
    libcurl4-openssl-dev \
    libncurses-dev \
    libssl-dev \
    libtinyxml2-dev \
    zlib1g-dev \
    ca-certificates \
    curl && \
  mkdir -p /tmp/rtorrent-build && \
  cd /tmp/rtorrent-build && \
  curl -fsSL -o libtorrent.tar.gz "https://github.com/rakshasa/rtorrent/releases/download/v${RTORRENT_VERSION}/libtorrent-${RTORRENT_VERSION}.tar.gz" && \
  curl -fsSL -o rtorrent.tar.gz "https://github.com/rakshasa/rtorrent/releases/download/v${RTORRENT_VERSION}/rtorrent-${RTORRENT_VERSION}.tar.gz" && \
  tar -xzf libtorrent.tar.gz && \
  cd "libtorrent-${RTORRENT_VERSION}" && \
  ./configure --prefix=/usr/local --disable-shared --enable-static --enable-aligned && \
  make -j"$(nproc)" && \
  make install && \
  cd /tmp/rtorrent-build && \
  tar -xzf rtorrent.tar.gz && \
  cd "rtorrent-${RTORRENT_VERSION}" && \
  ./configure --prefix=/usr/local --with-xmlrpc-tinyxml2 && \
  make -j"$(nproc)" && \
  make install && \
  rm -rf /tmp/rtorrent-build && \
  rm -rf /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG RTORRENT_VERSION
ARG TARGETARCH
USER root

ENV HOME=/tmp

RUN echo "*** Installing rtorrent runtime libraries and mediainfo ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libcurl4t64 \
    libtinyxml2-11 \
    libncurses6 \
    mediainfo && \
  rm -rf /var/lib/apt/lists/*

COPY --from=rtorrent-build /usr/local/bin/rtorrent /usr/local/bin/rtorrent
# nginx is dropped unless flood needs it (UNVERIFIED).

# flood comes from npm and runs on the base image's Node, which has full ICU.
# The pkg-built release binary embeds a small-icu Node without Intl.Segmenter and crashes.
RUN echo "*** Installing flood ${VERSION} ***" && \
  mkdir -p /app && \
  npm install --prefix /app --cache /tmp/npm-cache --omit=dev --no-audit --no-fund "flood@${VERSION}" && \
  ln -s /app/node_modules/flood/dist/index.js /app/flood && \
  chmod 0755 /app/node_modules/flood/dist/index.js && \
  rm -rf /tmp/npm-cache && \
  /app/flood --version

USER apps
COPY --chmod=0755 . /

EXPOSE 3000

VOLUME /config
