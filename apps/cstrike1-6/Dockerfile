FROM ghcr.io/trueforge-org/ubuntu:26.4@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG VENDOR

USER root

# Same SteamCMD install as apps/steamcmd, plus the 32-bit libs the upstream wrapper installs.
# UNVERIFIED: the lib32 packages may already come with steamcmd:i386; check on build.
RUN dpkg --add-architecture i386 && \
    apt-get update && \
    add-apt-repository -y multiverse && \
    apt-get update && \
    echo steamcmd steam/question select "I AGREE" | debconf-set-selections && \
    echo steamcmd steam/license note '' | debconf-set-selections && \
    apt-get install -y --no-install-recommends \
        steamcmd:i386=0~${VERSION} \
        lib32gcc-s1 \
        lib32stdc++6 \
        lib32z1 && \
    mkdir -p /usr/local/share/steamcmd && \
    ln -sf /usr/games/steamcmd /usr/local/share/steamcmd/steamcmd.sh && \
    mkdir -p /config && \
    chown -R apps:apps /config && \
    rm -rf /var/lib/apt/lists/*

COPY --chmod=0755 start.sh /start.sh

USER apps
COPY --chmod=0755 . /

ENV HOME=/config \
    TMPDIR=/tmp

ENTRYPOINT ["/start.sh"]

EXPOSE 27015/tcp 27015/udp

VOLUME /config
