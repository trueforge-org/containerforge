# Unresolved: Steam EULA licence string; game files and vendor keys are not part of the image.
FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237

ARG VERSION
ARG VENDOR

USER root

# Keep the base image's SteamCMD wrapper, because our /start.sh replaces it.
RUN cp /start.sh /usr/local/bin/steamcmd-init && \
    chmod 0755 /usr/local/bin/steamcmd-init

COPY --chmod=0755 start.sh /start.sh
USER apps
COPY --chmod=0755 . /
