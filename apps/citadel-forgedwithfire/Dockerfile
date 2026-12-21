FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237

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
