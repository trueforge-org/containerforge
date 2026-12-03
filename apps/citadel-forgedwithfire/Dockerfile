FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff

ARG VERSION
ARG VENDOR

ENV HOME=/config \
    XDG_DATA_HOME=/config \
    TMPDIR=/tmp \
    GAME_ID=489650

USER root

RUN mkdir -p /config && \
    chown -R apps:apps /config

COPY --chmod=0755 . /

USER apps

VOLUME /config
WORKDIR /config

ENTRYPOINT ["/start.sh"]
