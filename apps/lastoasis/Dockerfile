# Unresolved: Steam EULA licence string; game files and vendor keys are not part of the image.
FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:7e2426adb2b9f287be6d96ec32e218b6669f889214922c888b9028f6173908d8

ARG VERSION
ARG VENDOR

USER root

# Keep the base image's SteamCMD wrapper, because our /start.sh replaces it.
RUN cp /start.sh /usr/local/bin/steamcmd-init && \
    chmod 0755 /usr/local/bin/steamcmd-init

COPY --chmod=0755 start.sh /start.sh
USER apps
COPY --chmod=0755 . /
