FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS mediainfo-build

ARG VERSION
ARG MEDIAINFOLIB_VERSION
ARG ZENLIB_VERSION
USER root

RUN \
  echo "*** Installing build dependencies ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    pkg-config \
    zlib1g-dev \
    libtinyxml2-dev \
    python3 \
    qt6-base-dev \
    qt6-l10n-tools \
    qt6-svg-dev \
    qt6-tools-dev-tools && \
  rm -rf /var/lib/apt/lists/*

# Upstream publishes no checksums for these tarballs, so the tags are pinned by URL.
RUN \
  echo "*** Downloading sources ***" && \
  mkdir -p /tmp/src && \
  curl -fsSL "https://github.com/MediaArea/ZenLib/archive/refs/tags/v${ZENLIB_VERSION}.tar.gz" | tar -xz -C /tmp/src && \
  curl -fsSL "https://github.com/MediaArea/MediaInfoLib/archive/refs/tags/v${MEDIAINFOLIB_VERSION}.tar.gz" | tar -xz -C /tmp/src && \
  curl -fsSL "https://github.com/MediaArea/MediaInfo/archive/refs/tags/v${VERSION}.tar.gz" | tar -xz -C /tmp/src

RUN \
  echo "*** Building ZenLib ***" && \
  cmake -S /tmp/src/ZenLib-${ZENLIB_VERSION}/Project/CMake -B /tmp/build/zenlib \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/opt/mediainfo \
    -DCMAKE_INSTALL_LIBDIR=lib && \
  cmake --build /tmp/build/zenlib -j"$(nproc)" && \
  cmake --install /tmp/build/zenlib && \
  echo "*** Building MediaInfoLib ***" && \
  cmake -S /tmp/src/MediaInfoLib-${MEDIAINFOLIB_VERSION}/Project/CMake -B /tmp/build/mediainfolib \
    -DBUILD_SHARED_LIBS=ON \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/opt/mediainfo \
    -DCMAKE_INSTALL_LIBDIR=lib && \
  cmake --build /tmp/build/mediainfolib -j"$(nproc)" && \
  cmake --install /tmp/build/mediainfolib && \
  echo "*** Building MediaInfo CLI ***" && \
  cmake -S /tmp/src/MediaInfo-${VERSION}/Project/CMake/CLI -B /tmp/build/mediainfo-cli \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/opt/mediainfo \
    -DCMAKE_PREFIX_PATH=/opt/mediainfo \
    -DMEDIAINFO_CLI_STATIC=OFF && \
  cmake --build /tmp/build/mediainfo-cli -j"$(nproc)" && \
  cmake --install /tmp/build/mediainfo-cli

# The GUI has no CMake project upstream, only qmake. The qmake file generates the translations with
# lupdate and lrelease (Qt6 tools live in /usr/lib/qt6/bin) and finds MediaInfoLib and ZenLib through pkg-config.
# The CLI is built with MEDIAINFO_CLI_STATIC=OFF and loads libmediainfo.so at runtime, so MediaInfoLib is built shared.
RUN \
  echo "*** Building MediaInfo GUI ***" && \
  export PATH="/usr/lib/qt6/bin:${PATH}" \
         PKG_CONFIG_PATH=/opt/mediainfo/lib/pkgconfig && \
  mkdir -p /tmp/build/mediainfo-gui && \
  cd /tmp/build/mediainfo-gui && \
  qmake6 /tmp/src/MediaInfo-${VERSION}/Project/QMake/GUI/MediaInfoQt.pro \
    CONFIG+=link_pkgconfig \
    INCLUDEPATH+=/opt/mediainfo/include && \
  make -j"$(nproc)" && \
  install -D -m 0755 mediainfo-gui /opt/mediainfo/bin/mediainfo-gui

# Work out the runtime packages from the binaries and the Qt xcb platform plugin, so the package
# names do not have to be guessed. Libraries under /opt/mediainfo ship in the COPY below.
RUN \
  echo "*** Resolving runtime packages ***" && \
  { ldd /opt/mediainfo/bin/mediainfo /opt/mediainfo/bin/mediainfo-gui $(find /usr/lib -name 'libqxcb.so' -path '*platforms*') /opt/mediainfo/lib/*.so* 2>/dev/null || true; } | \
    awk '/=> \//{print $3}' | grep -v '^/opt/mediainfo' | xargs -r -n1 readlink -f | sort -u | \
    { xargs -r dpkg -S 2>/dev/null || true; } | cut -d: -f1 | sort -u > /opt/mediainfo/runtime-packages.txt && \
  test -s /opt/mediainfo/runtime-packages.txt

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

USER root

RUN \
  echo "*** Installing runtime dependencies ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    xvfb \
    x11vnc \
    xkb-data \
    libgl1-mesa-dri \
    fonts-dejavu-core && \
  rm -rf /var/lib/apt/lists/*

COPY --from=mediainfo-build /opt/mediainfo/ /opt/mediainfo/

RUN \
  echo "*** Installing resolved runtime packages ***" && \
  apt-get update && \
  xargs -a /opt/mediainfo/runtime-packages.txt apt-get install -y --no-install-recommends && \
  rm -rf /var/lib/apt/lists/* && \
  echo "*** Registering shared libraries and creating /config ***" && \
  echo /opt/mediainfo/lib > /etc/ld.so.conf.d/mediainfo.conf && \
  ldconfig && \
  mkdir -p /config && \
  chown apps:apps /config

ENV HOME=/config \
    XDG_CACHE_HOME=/tmp/.cache

USER apps
COPY --chmod=0755 . /

EXPOSE 5900
VOLUME /config
VOLUME /storage
