FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG RTORRENT_VERSION
ARG TARGETARCH
USER root

ENV HOME=/tmp

# Only amd64: the flood asset URL below is flood-linux-x64. No arm64 asset is confirmed.
# Ubuntu 26.04 ships rtorrent 0.9.8, not RTORRENT_VERSION, so rtorrent and libtorrent are built from the upstream release tarballs.
# The SHA256 values were computed from the downloaded tarballs (upstream publishes no checksum file).
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:f01a4295f711d7b14378bedf91fc81b83835ba063493140e22fd08b030ce634a AS rtorrent-build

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
  echo "6e920be2d548d1b4a57221566d7297c656812f1ffade38f0e633d05a3fc12583  libtorrent.tar.gz" | sha256sum -c - && \
  curl -fsSL -o rtorrent.tar.gz "https://github.com/rakshasa/rtorrent/releases/download/v${RTORRENT_VERSION}/rtorrent-${RTORRENT_VERSION}.tar.gz" && \
  echo "baaa11030634bae737659f0ba55b62cba19e9cb3da48654b45eb295e14ea5d51  rtorrent.tar.gz" | sha256sum -c - && \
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

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:f01a4295f711d7b14378bedf91fc81b83835ba063493140e22fd08b030ce634a

ARG VERSION
ARG RTORRENT_VERSION
ARG TARGETARCH
USER root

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

# UNVERIFIED: no checksum is published for the flood binary. Pin a SHA256 computed from the release once known.
RUN echo "*** Installing flood ${VERSION} ***" && \
  mkdir -p /app && \
  curl -fsSL -o /app/flood \
    "https://github.com/jesec/flood/releases/download/v${VERSION}/flood-linux-x64" && \
  chmod 0755 /app/flood
# UNVERIFIED: flood and rtorrent license texts are not yet read, so no license file is shipped.

USER apps
COPY --chmod=0755 . /

EXPOSE 3000

VOLUME /config
