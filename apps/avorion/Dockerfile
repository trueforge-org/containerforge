# Base is the ContainerForge steamcmd image (apps/steamcmd). Tag must match VERSION in docker-bake.hcl.
ARG VERSION=20180105@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237
FROM ghcr.io/trueforge-org/steamcmd:${VERSION}

ARG VERSION

ENV \
  HOME=/config \
  XDG_DATA_HOME=/config \
  STEAM_INSTALL_DIR=/config/serverfiles \
  TZ=Etc/UTC

USER apps
COPY --chmod=0755 . /

# The launcher lives in scripts/ so it does not replace the base /start.sh (the SteamCMD wrapper).
ENTRYPOINT ["/scripts/avorion-start.sh"]

VOLUME /config
