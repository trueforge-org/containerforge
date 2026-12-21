# Base is the ContainerForge steamcmd image (apps/steamcmd). It is published under the raw tag without the
# "-5build1" revision suffix (20180105), so the FROM tag is not ${VERSION}.
ARG VERSION=20180105-5build1
FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237

ARG VERSION

ENV \
  HOME=/config \
  XDG_DATA_HOME=/config \
  STEAM_APP_IDS=600760 \
  STEAM_INSTALL_DIR=/config/stationeers \
  TZ=Etc/UTC

USER apps
COPY --chmod=0755 . /

# The launcher lives in scripts/ so it does not replace the base /start.sh (the SteamCMD wrapper).
ENTRYPOINT ["/scripts/stationeers-start.sh"]

EXPOSE 27015/udp 27500/udp
VOLUME /config
