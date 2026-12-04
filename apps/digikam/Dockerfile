FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config \
  XDG_CACHE_HOME=/tmp/cache \
  TZ=Etc/UTC

# The AppImage is x86-64 only (upstream drops aarch64). Fails on other arches.
# UNVERIFIED: no checksum is published by the mirror. The detached .sig is fetched
# but NOT verified: the KDE signing key fingerprint is UNVERIFIED (plan section 4).
RUN echo "*** Installing digiKam ***" && \
  [ "$TARGETARCH" = "amd64" ] || { echo "digikam: amd64 only" >&2; exit 1; } && \
  curl -fL -o /tmp/digikam.appimage \
    "https://mirrors.mit.edu/kde/stable/digikam/${VERSION}/digiKam-${VERSION}-Qt6-x86-64.appimage" && \
  curl -fL -o /tmp/digikam.appimage.sig \
    "https://mirrors.mit.edu/kde/stable/digikam/${VERSION}/digiKam-${VERSION}-Qt6-x86-64.appimage.sig" && \
  chmod +x /tmp/digikam.appimage && \
  cd /tmp && \
  ./digikam.appimage --appimage-extract && \
  mv /tmp/squashfs-root /app/digikam && \
  echo "*** Cleaning Up ***" && \
  rm -f /tmp/digikam.appimage /tmp/digikam.appimage.sig && \
  chown -R apps:apps /app/digikam && chmod -R 755 /app/digikam

# The AppImage bundles most Qt and KDE libraries but expects these system libraries
# from the base image (ldd on usr/bin/digikam shows them missing). digiKam is a Qt GUI
# app, so it runs against Xvfb, which start.sh launches. Upstream also installs chromium,
# caja and mariadb-server; they are left out until a test shows a missing dependency.
RUN echo "**** install X11 and Qt runtime libraries ****" && \
  apt-get update && apt-get install -y --no-install-recommends \
    libasound2t64 \
    libdrm2 \
    libharfbuzz0b \
    libice6 \
    libsm6 \
    libx11-6 \
    libxcb-dri3-0 \
    libxcb1 \
    xvfb && \
  echo "**** cleanup ****" && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/*

USER apps
COPY --chmod=0755 . /

WORKDIR /config
EXPOSE 3001
VOLUME /config
