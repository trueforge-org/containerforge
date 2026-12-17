FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4 AS makemkv-build

ARG VERSION
USER root

# Build dependencies for makemkv-oss (read from the tarball's own Makefile.in/configure).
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

WORKDIR /tmp/makemkv
RUN \
    echo "**** fetch sources ****" && \
    curl -fsSL -o "makemkv-bin-${VERSION}.tar.gz" "https://www.makemkv.com/download/makemkv-bin-${VERSION}.tar.gz" && \
    curl -fsSL -o "makemkv-oss-${VERSION}.tar.gz" "https://www.makemkv.com/download/makemkv-oss-${VERSION}.tar.gz"

RUN \
    echo "**** build makemkv-oss ****" && \
    tar -xzf "makemkv-oss-${VERSION}.tar.gz" && \
    cd "makemkv-oss-${VERSION}" && \
    ./configure --prefix=/opt/makemkv && \
    make -j"$(nproc)" && \
    make DESTDIR=/out install

RUN \
    echo "**** install makemkv-bin ****" && \
    tar -xzf "makemkv-bin-${VERSION}.tar.gz" && \
    cd "makemkv-bin-${VERSION}" && \
    mkdir -p tmp && touch tmp/eula_accepted && \
    make DESTDIR=/out PREFIX=/opt/makemkv install

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

ARG VERSION
USER root

RUN \
    echo "**** install runtime deps ****" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        fonts-croscore \
        libavcodec62 \
        libavutil60 \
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
