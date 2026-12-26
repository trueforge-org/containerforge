# The registry publishes the steamcmd image for VERSION 20180105-5build1 under the tag 20180105 (the deb build suffix is dropped).
ARG VERSION=20180105-5build1
FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:7e2426adb2b9f287be6d96ec32e218b6669f889214922c888b9028f6173908d8

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config \
    TMPDIR=/tmp

USER apps
# start.sh replaces the base image's /start.sh (the SteamCMD wrapper). This image runs SteamCMD directly.
COPY --chmod=0755 . /

VOLUME /config

CMD ["/start.sh"]
