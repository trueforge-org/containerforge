FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config \
  XDG_CACHE_HOME=/tmp/.cache \
  SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt

# Upstream publishes no checksum for the AppImage. The sha256 values below were
# computed locally from the v${VERSION} release assets (plan section 10) and must be
# recomputed whenever VERSION changes.
RUN echo "*** Installing OrcaSlicer ***" && \
  case "$TARGETARCH" in \
    amd64) ORCA_ARCH=""; ORCA_SHA256="9f267beb0d6264d0326c888616d2a5a81461acb847de1c44a5a3178b3049b89a" ;; \
    arm64) ORCA_ARCH="aarch64_"; ORCA_SHA256="c81ccb6553e92d138d3a67e887029cf82f7f68c44df7a6c9fea9eb0675f53810" ;; \
    *) echo "unsupported arch $TARGETARCH" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/orca.AppImage \
    "https://github.com/OrcaSlicer/OrcaSlicer/releases/download/v${VERSION}/OrcaSlicer_Linux_AppImage_Ubuntu2404_${ORCA_ARCH}V${VERSION}.AppImage" && \
  echo "${ORCA_SHA256}  /tmp/orca.AppImage" | sha256sum -c - && \
  cd /tmp && \
  chmod +x orca.AppImage && \
  ./orca.AppImage --appimage-extract && \
  mv squashfs-root /app/orcaslicer && \
  rm -f /tmp/orca.AppImage && \
  sed -i "1a export GDK_BACKEND=x11" /app/orcaslicer/AppRun && \
  echo "*** Cleaning Up ***" && \
  chown -R apps:apps /app/orcaslicer && chmod -R 755 /app/orcaslicer

RUN echo "*** Installing display stack and host runtime libraries ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libatk1.0-0t64 \
    libcairo-gobject2 \
    libcairo2 \
    libegl1 \
    libgdk-pixbuf-2.0-0 \
    libgl1 \
    libgl1-mesa-dri \
    libglx-mesa0 \
    libglx0 \
    libgstreamer-plugins-base1.0-0 \
    libgtk-3-0t64 \
    libharfbuzz0b \
    libopengl0 \
    libpango-1.0-0 \
    libpangocairo-1.0-0 \
    libpangoft2-1.0-0 \
    libsecret-1-0 \
    libsoup-3.0-0 \
    libwayland-client0 \
    libwayland-egl1 \
    libwayland-server0 \
    libwebkit2gtk-4.1-0 \
    libx11-6 \
    libxcb1 \
    libxkbcommon0 \
    libxkbcommon-x11-0 \
    xauth \
    xvfb && \
  rm -rf /var/lib/apt/lists/*

USER apps
COPY --chmod=0755 . /

WORKDIR /config
EXPOSE 3001
VOLUME /config
