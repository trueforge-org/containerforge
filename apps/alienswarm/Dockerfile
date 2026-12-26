# UNVERIFIED: pin a digest once ghcr.io/trueforge-org/steamcmd is published.
ARG VERSION=20180105.0.0@sha256:7e2426adb2b9f287be6d96ec32e218b6669f889214922c888b9028f6173908d8
FROM ghcr.io/trueforge-org/steamcmd:${VERSION}

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config

COPY --chmod=0755 . /

EXPOSE 27015/udp 27015/tcp
VOLUME /config

USER apps
