FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config

EXPOSE 2302/udp 27016/udp
VOLUME /config

USER apps
COPY --chmod=0755 . /
