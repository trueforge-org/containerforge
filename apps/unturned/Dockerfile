FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:7e2426adb2b9f287be6d96ec32e218b6669f889214922c888b9028f6173908d8

ARG VERSION
ARG VENDOR

ENV HOME=/config \
    TMPDIR=/tmp

# Replaces the base /start.sh (plan section 10). Rename if that matters.
COPY --chmod=0755 start.sh /start.sh

USER apps
COPY --chmod=0755 . /

ENTRYPOINT ["/start.sh"]

EXPOSE 27015/udp

VOLUME /config
