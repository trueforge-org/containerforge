FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:7e2426adb2b9f287be6d96ec32e218b6669f889214922c888b9028f6173908d8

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
