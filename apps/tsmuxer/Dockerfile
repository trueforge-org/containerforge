# arm64 is not built: upstream publishes no arm64 release asset.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
# SHA-256 of tsMuxerGUI-${VERSION}-x86_64.AppImage. Upstream publishes no checksum, so this was computed from
# the downloaded GitHub release asset for 2.7.0. Update it together with VERSION.
ARG SHA256_TSMUXER_APPIMAGE_AMD64="ac818761a3571ef907f17a7a85e6ce0b050c005dcb3302d2124bf774857a6cf5"
USER root

RUN case "${TARGETARCH}" in amd64) ;; *) echo "tsmuxer: no upstream build for ${TARGETARCH}" >&2; exit 1 ;; esac

RUN \
  echo "*** Installing desktop and VNC runtime ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    xvfb \
    x11vnc \
    xkb-data \
    libqt5gui5 \
    libqt5widgets5 \
    libqt5multimedia5 \
    fonts-croscore \
    adwaita-qt && \
  rm -rf /var/lib/apt/lists/*

# The upstream AppImage is extracted at build time, so the runtime needs no FUSE and no exec on /tmp.
RUN \
  echo "*** Installing tsMuxerGUI ${VERSION} ***" && \
  mkdir -p /tmp/tsmuxer && \
  cd /tmp/tsmuxer && \
  curl -fL -o tsmuxer.AppImage \
    "https://github.com/justdan96/tsMuxer/releases/download/${VERSION}/tsMuxerGUI-${VERSION}-x86_64.AppImage" && \
  echo "${SHA256_TSMUXER_APPIMAGE_AMD64}  tsmuxer.AppImage" | sha256sum -c - && \
  chmod +x tsmuxer.AppImage && \
  ./tsmuxer.AppImage --appimage-extract && \
  mkdir -p /app/tsmuxer && \
  mv squashfs-root /app/tsmuxer/ && \
  chmod -R a+rX /app/tsmuxer && \
  cd / && \
  rm -rf /tmp/tsmuxer

# The release zip is binaries only, so the licence comes from the source tarball of the same tag.
RUN \
  echo "*** Installing licence ***" && \
  mkdir -p /usr/share/licenses/tsmuxer && \
  curl -fL "https://github.com/justdan96/tsMuxer/archive/refs/tags/${VERSION}.tar.gz" \
    | tar -xz -C /tmp --wildcards '*/LICENSE' && \
  install -m 0644 /tmp/tsMuxer-*/LICENSE /usr/share/licenses/tsmuxer/LICENSE && \
  rm -rf /tmp/tsMuxer-*

ENV HOME=/config \
    XDG_CACHE_HOME=/tmp/cache \
    XDG_RUNTIME_DIR=/tmp/runtime

RUN mkdir -p /config && chown apps:apps /config

USER apps
COPY --chmod=0755 . /

EXPOSE 5900
VOLUME /config
VOLUME /storage
