FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config

EXPOSE 2302/udp 27016/udp
VOLUME /config

USER apps
COPY --chmod=0755 . /
