FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:7e2426adb2b9f287be6d96ec32e218b6669f889214922c888b9028f6173908d8

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config

USER root
# This image replaces /start.sh, and the base steamcmd wrapper calls /start.sh,
# so keep the base script under another name for start.sh to call.
RUN cp /start.sh /usr/local/bin/steamcmd-base.sh && \
    chmod 0755 /usr/local/bin/steamcmd-base.sh

COPY --chmod=0755 . /

EXPOSE 7777/udp 27015/udp
VOLUME /config

USER apps
