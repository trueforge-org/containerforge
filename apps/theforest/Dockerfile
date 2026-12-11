# VERSION selects the published ghcr.io/trueforge-org/steamcmd tag (plan section 3).
# 20180105-5build1 is not published; 20180105.0.0 is.
ARG VERSION
FROM ghcr.io/trueforge-org/steamcmd:${VERSION}

ARG VERSION
USER root

# UNVERIFIED: package names on ubuntu 26.04 (wine64 may be transitional; check with apt-cache policy).
# The game server is a Windows binary, so it runs under Wine with Xvfb as the display.
RUN \
    echo "**** install wine and xvfb ****" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        wine64=10.0~repack-12ubuntu1 \
        xvfb=2:21.1.22-1ubuntu1.3 && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

ENV HOME=/config

# add local files (replaces /start.sh of the base image, see start.sh)
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 27015/udp 27016/udp 8766/udp
VOLUME /config
