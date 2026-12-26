FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:7e2426adb2b9f287be6d96ec32e218b6669f889214922c888b9028f6173908d8

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config

# start.sh replaces the base /start.sh. The base /usr/local/bin/steamcmd wrapper still execs /start.sh (see plan section 10).
# The root-owned /start.sh is overwritten by COPY . / below.
EXPOSE 7777/udp 7778/udp 27015/udp
VOLUME /config

USER apps
COPY --chmod=0755 . /
