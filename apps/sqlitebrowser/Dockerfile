
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION=3.13.1
ARG TARGETARCH
# UNVERIFIED: no upstream checksum or signature for the AppImage. Pinned to the sha256 of the v3.13.1 asset as downloaded on 2026-12-02. Empty fails closed.
ARG APPIMAGE_SHA256=c2fd0c27c84777747527e1b28deccc824bc88eeb47f36a9575bf1ba0a5a38453
USER root

ENV \
  HOME=/config \
  XDG_CONFIG_HOME=/config/xdg \
  XDG_CACHE_HOME=/tmp/cache \
  XDG_RUNTIME_DIR=/tmp/runtime

# sqlitebrowser is a Qt GUI and needs an X display. start.sh runs Xvfb on :99.
# libegl1 and libharfbuzz0b are the shared libraries the AppImage build needs that the base image lacks.
RUN echo "*** Installing Xvfb and Qt runtime libraries ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends xvfb libegl1 libharfbuzz0b && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

RUN echo "*** Installing DB Browser for SQLite ***" && \
  if [ "$TARGETARCH" = "amd64" ]; then \
    curl -fsSL -o \
      /tmp/sqlitebrowser.AppImage \
      "https://github.com/sqlitebrowser/sqlitebrowser/releases/download/v${VERSION}/DB.Browser.for.SQLite-v${VERSION}-x86.64-v2.AppImage" && \
    echo "${APPIMAGE_SHA256}  /tmp/sqlitebrowser.AppImage" | sha256sum -c - && \
    chmod +x /tmp/sqlitebrowser.AppImage && \
    cd /tmp && /tmp/sqlitebrowser.AppImage --appimage-extract && \
    mv /tmp/squashfs-root /app/sqlitebrowser && \
    chown -R apps:apps /app/sqlitebrowser && chmod -R 755 /app/sqlitebrowser && \
    # AppRun finds its libraries from the directory of $0, so a symlink to it breaks. Call it through a wrapper.
    printf '#!/bin/sh\nexec /app/sqlitebrowser/AppRun "$@"\n' > /usr/local/bin/sqlitebrowser && \
    chmod 0755 /usr/local/bin/sqlitebrowser ; \
  elif [ "$TARGETARCH" = "arm64" ]; then \
    apt-get update && \
    apt-get install -y --no-install-recommends sqlitebrowser=${VERSION}-1 && \
    ln -s /usr/bin/sqlitebrowser /usr/local/bin/sqlitebrowser && \
    # UNVERIFIED: package binary name and version match on arm64 (confirm with dpkg -L)
    apt-get clean && rm -rf /var/lib/apt/lists/* ; \
  else \
    echo "unsupported arch: $TARGETARCH" && exit 1 ; \
  fi && \
  echo "*** Installing license ***" && \
  mkdir -p /usr/share/licenses/sqlitebrowser && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/sqlitebrowser.AppImage /var/tmp/* /tmp/*

# UNVERIFIED: the license files (LICENSE-MPL-2.0 and LICENSE-GPL-3.0) are not copied yet. Copy them from the source repo once the file names are checked.
# UNVERIFIED: Qt runtime libraries missing on resolute. Install only what the first run reports missing, and record each one.

USER apps
COPY --chmod=0755 . /

# EXPOSE is left open until the display stack is decided (plan section 10).

VOLUME /config
