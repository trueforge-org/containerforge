FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS avidemux-build

ARG VERSION
USER root

# Ubuntu 26.04 ships no Avidemux package, so Avidemux is built from the upstream source tarball.
# Optional codec plugins are only built when their dev package is present, so a missing one only drops that plugin.
RUN \
    echo "**** install build dependencies ****" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        bzip2 \
        cmake \
        libasound2-dev \
        libfaad-dev \
        libfribidi-dev \
        libgl-dev \
        libglu1-mesa-dev \
        libjpeg-dev \
        libmp3lame-dev \
        libogg-dev \
        libopencore-amrnb-dev \
        libopus-dev \
        libpng-dev \
        libpulse-dev \
        libqt5opengl5-dev \
        libsqlite3-dev \
        libtwolame-dev \
        libva-dev \
        libvdpau-dev \
        libvorbis-dev \
        libvpx-dev \
        libx264-dev \
        libx265-dev \
        libxext-dev \
        libxml2-dev \
        libxv-dev \
        libxvidcore-dev \
        nasm \
        pkg-config \
        qtbase5-dev \
        qttools5-dev \
        qttools5-dev-tools \
        yasm \
        zlib1g-dev && \
    rm -rf /var/lib/apt/lists/*

# The bundled FFmpeg 4.4.2 inline asm in mathops.h gives GCC 15 a wrong shift count operand (a 32-bit register or a negative immediate), so it is patched to %b1 with a 0xFF mask.
# The x265 encoder plugin assigns a strdup() pointer to rc.statFileName, which is a char array in current x265, so it copies instead.
# Upstream publishes no checksum for the tarball, so this SHA-256 was computed from the 2.8.1 download. Update it with VERSION.
RUN \
    echo "**** download and build avidemux ${VERSION} ****" && \
    mkdir -p /tmp/avidemux && \
    curl -fsSL -o /tmp/avidemux.tar.gz \
        "https://downloads.sourceforge.net/project/avidemux/avidemux/${VERSION}/avidemux_${VERSION}.tar.gz" && \
    echo "77d9bdca8683ce57c192b69d207cfab7cf92a7759ce0f63fa37b5c8e42ad3da2  /tmp/avidemux.tar.gz" | sha256sum -c - && \
    tar xzf /tmp/avidemux.tar.gz -C /tmp/avidemux --strip-components=1 && \
    cd /tmp/avidemux && \
    ( cd avidemux_core/ffmpeg_package && mkdir ff-src && tar xjf ffmpeg-*.tar.bz2 -C ff-src && \
      sed -i -E 's/"(shr|sar)l %1, %0/"\1l %b1, %0/; s/"ic" \(\(uint8_t\)\(-s\)\)/"ic" (((uint8_t)(-s)) \& 0xFF)/' ff-src/*/libavcodec/x86/mathops.h && \
      grep -q '0xFF' ff-src/*/libavcodec/x86/mathops.h && \
      tar cjf ffmpeg-*.tar.bz2 -C ff-src "$(ls ff-src)" && rm -rf ff-src ) && \
    sed -i -E 's/param\.rc\.statFileName ?= ?strdup\(([A-Za-z_]+)\);/strncpy(param.rc.statFileName, \1, sizeof(param.rc.statFileName) - 1);/' avidemux_plugins/ADM_videoEncoder/x265/ADM_x265Setup.cpp && \
    ! grep -n 'statFileName *= *strdup' avidemux_plugins/ADM_videoEncoder/x265/ADM_x265Setup.cpp && \
    chmod +x bootStrap.bash && \
    CMAKE_POLICY_VERSION_MINIMUM=3.5 \
    CFLAGS="-fPIC -std=gnu17 -Wno-implicit-function-declaration -Wno-incompatible-pointer-types -Wno-int-conversion" \
    CXXFLAGS="-fPIC -Wno-narrowing -Wno-reserved-user-defined-literal" \
    ./bootStrap.bash --without-cli && \
    test -x /tmp/avidemux/install/usr/bin/avidemux3_qt5

# Work out the runtime packages from the built binaries and the Qt xcb platform plugin, so the package
# names do not have to be guessed. Libraries built here ship in the COPY of /usr below.
RUN \
    echo "**** resolve runtime packages ****" && \
    export LD_LIBRARY_PATH=/tmp/avidemux/install/usr/lib && \
    { ldd /tmp/avidemux/install/usr/bin/avidemux3_qt5 \
        $(find /tmp/avidemux/install/usr/lib -name '*.so*' -type f) \
        $(find /usr/lib -name 'libqxcb.so' -path '*platforms*') 2>/dev/null || true; } | \
        awk '/=> \//{print $3}' | grep -v '^/tmp/avidemux' | xargs -r -n1 readlink -f | sort -u | \
        { xargs -r dpkg -S 2>/dev/null || true; } | cut -d: -f1 | sort -u > /tmp/avidemux/install/runtime-packages.txt && \
    test -s /tmp/avidemux/install/runtime-packages.txt

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

USER root

COPY --from=avidemux-build /tmp/avidemux/install/usr/ /usr/
COPY --from=avidemux-build /tmp/avidemux/install/runtime-packages.txt /tmp/runtime-packages.txt

# Desktop layer: Xvfb, x11vnc and noVNC (websockify) on top of the resolved Avidemux runtime packages.
RUN \
    echo "**** install runtime packages and desktop ****" && \
    apt-get update && \
    xargs -a /tmp/runtime-packages.txt apt-get install -y --no-install-recommends \
        fonts-noto-core \
        libgl1-mesa-dri \
        novnc \
        websockify \
        x11vnc \
        xvfb && \
    rm -f /tmp/runtime-packages.txt && \
    echo "**** filesystem setup ****" && \
    ldconfig && \
    mkdir -p /config /storage && \
    chown apps:apps /config /storage && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

ENV HOME=/config \
    XDG_CONFIG_HOME=/config/xdg/config \
    XDG_DATA_HOME=/config/xdg/data \
    XDG_CACHE_HOME=/tmp/xdg/cache \
    DISPLAY=:1

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 5800 5900
VOLUME /config

WORKDIR /config
