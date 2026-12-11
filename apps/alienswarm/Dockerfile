# UNVERIFIED: pin a digest once ghcr.io/trueforge-org/steamcmd is published.
ARG VERSION=20180105.0.0@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff
FROM ghcr.io/trueforge-org/steamcmd:${VERSION}

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config

COPY --chmod=0755 . /

EXPOSE 27015/udp 27015/tcp
VOLUME /config

USER apps
