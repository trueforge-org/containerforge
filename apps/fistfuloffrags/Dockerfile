# The registry publishes the steamcmd image for VERSION 20180105-5build1 under the tag 20180105 (the deb build suffix is dropped).
ARG VERSION=20180105-5build1
FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config \
    TMPDIR=/tmp

USER apps
# start.sh replaces the base image's /start.sh (the SteamCMD wrapper). This image runs SteamCMD directly.
COPY --chmod=0755 . /

VOLUME /config

CMD ["/start.sh"]
