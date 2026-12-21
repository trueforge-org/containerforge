FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config \
    TMPDIR=/tmp

# The ghcr.io/trueforge-org/steamcmd:20180105-5build1 base tag is not published (manifest unknown),
# so SteamCMD is installed here with the same steps as apps/steamcmd (amd64 only, 32-bit SteamCMD binary).
USER root

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN dpkg --add-architecture i386 && \
    apt-get update && \
    add-apt-repository -y multiverse && \
    apt-get update && \
    echo steamcmd steam/question select "I AGREE" | debconf-set-selections && \
    echo steamcmd steam/license note '' | debconf-set-selections && \
    apt-get install -y --no-install-recommends steamcmd:i386=0~${VERSION} && \
    mkdir -p /usr/local/share/steamcmd && \
    ln -sf /usr/games/steamcmd /usr/local/share/steamcmd/steamcmd.sh && \
    printf '%s' "0~${VERSION}" > /usr/local/share/steamcmd/.package-version && \
    mkdir -p /config && \
    chown -R apps:apps /config && \
    rm -rf /var/lib/apt/lists/*

# 7778/udp (game port from -port=7778) is not added until its protocol is confirmed.
EXPOSE 8778/udp 27015/udp
VOLUME /config

USER apps
COPY --chmod=0755 . /
