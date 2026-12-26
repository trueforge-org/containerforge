# UNVERIFIED: Steam app id 294420 is not confirmed (plan.md section 1). Do not build until it is.
# Base: apps/steamcmd provides SteamCMD and the 32-bit libraries. The registry digest is not in the plan, so pin it at build time.
ARG VERSION=20180105-5build1
# Published steamcmd tags drop the Debian revision (see .github/actions/app-versions), so use the upstream part.
ARG BASE_VERSION=20180105@sha256:7e2426adb2b9f287be6d96ec32e218b6669f889214922c888b9028f6173908d8
FROM ghcr.io/trueforge-org/steamcmd:${BASE_VERSION}

ARG VERSION

USER root

ENV \
  HOME=/config \
  STEAM_APP_IDS=294420 \
  STEAM_INSTALL_DIR=/config/steamapps

# start.sh replaces the base /start.sh. The base /usr/local/bin/steamcmd wrapper calls that file, but this image does not use the wrapper.
USER apps
COPY --chmod=0755 . /

VOLUME /config
