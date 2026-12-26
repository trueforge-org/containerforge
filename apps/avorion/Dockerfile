# Base is the ContainerForge steamcmd image (apps/steamcmd). Tag must match VERSION in docker-bake.hcl.
ARG VERSION=20180105@sha256:7e2426adb2b9f287be6d96ec32e218b6669f889214922c888b9028f6173908d8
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
