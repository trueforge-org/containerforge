# Base is the ContainerForge steamcmd image (apps/steamcmd). Tag must match VERSION in docker-bake.hcl.
ARG VERSION=20180105@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff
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
