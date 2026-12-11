FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS makemkv-build

ARG VERSION
USER root

# Build dependencies for makemkv-oss, taken from its configure script (ffmpeg libavcodec/libavutil,
# Qt5 Core/Gui/Widgets, zlib, openssl, expat). Qt5DBus headers come from qtbase5-dev, not a separate package.
RUN \
    echo "**** install build deps ****" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        libavcodec-dev \
        libavutil-dev \
        libexpat1-dev \
        libssl-dev \
        pkg-config \
        qtbase5-dev \
        zlib1g-dev && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Download the vendor tarballs and the checksum list, then verify. The PGP signature of the
# checksum list is NOT verified here (known gap, state it in the PR).
WORKDIR /tmp/makemkv
RUN \
    echo "**** fetch and verify sources ****" && \
    curl -fsSL -o "makemkv-bin-${VERSION}.tar.gz" "https://www.makemkv.com/download/makemkv-bin-${VERSION}.tar.gz" && \
    curl -fsSL -o "makemkv-oss-${VERSION}.tar.gz" "https://www.makemkv.com/download/makemkv-oss-${VERSION}.tar.gz" && \
    curl -fsSL -o makemkv-sha.txt "https://www.makemkv.com/download/makemkv-sha-${VERSION}.txt" && \
    grep -E "makemkv-(bin|oss)-${VERSION}\.tar\.gz" makemkv-sha.txt | sha256sum -c -

# makemkv-oss is an autotools tree: configure, then make, then install. The prefix must be set on
# configure (the Makefile reads it from there, not from a PREFIX= argument to make).
RUN \
    echo "**** build makemkv-oss ****" && \
    tar -xzf "makemkv-oss-${VERSION}.tar.gz" && \
    cd "makemkv-oss-${VERSION}" && \
    ./configure --prefix=/opt/makemkv && \
    make && \
    make DESTDIR=/out install

RUN \
    echo "**** install makemkv-bin ****" && \
    tar -xzf "makemkv-bin-${VERSION}.tar.gz" && \
    cd "makemkv-bin-${VERSION}" && \
    mkdir -p tmp && touch tmp/eula_accepted && \
    make DESTDIR=/out PREFIX=/opt/makemkv install

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
USER root

# UNVERIFIED: runtime packages on ubuntu 26.04. Upstream also installs openjdk8-jre-base (Alpine); purpose not checked, not installed here.
RUN \
    echo "**** install runtime deps ****" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        fonts-croscore \
        libqt5core5t64 \
        libqt5gui5 \
        libqt5network5 \
        libqt5widgets5 \
        libqt5x11extras5 \
        libqt5xml5 \
        lsscsi \
        novnc \
        sg3-utils \
        websockify \
        x11vnc \
        x11-utils \
        xvfb && \
    echo "**** license ****" && \
    mkdir -p /usr/share/licenses/makemkv && \
    echo "UNVERIFIED: MakeMKV license texts (makemkv-oss and makemkv-bin EULA) to be copied from the tarballs in the build stage." \
        > /usr/share/licenses/makemkv/NOTICE && \
    echo "**** filesystem setup ****" && \
    mkdir -p /config /storage /output && \
    chown apps:apps /config /storage /output && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

COPY --from=makemkv-build /out/opt/makemkv /opt/makemkv
RUN chown -R apps:apps /opt/makemkv && chmod -R 0755 /opt/makemkv

ENV HOME=/config \
    XDG_CACHE_HOME=/tmp/xdg/cache \
    DISPLAY=:1

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 5800 5900
VOLUME /config

WORKDIR /tmp
