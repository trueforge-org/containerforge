# The registry publishes the steamcmd image for VERSION 20180105-5build1 under the tag 20180105 (the deb build suffix is dropped).
ARG VERSION=20180105-5build1
FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config \
    TMPDIR=/tmp

USER apps
# start.sh replaces the base image's /start.sh (the SteamCMD wrapper). This image runs SteamCMD directly.
COPY --chmod=0755 . /

VOLUME /config

CMD ["/start.sh"]
