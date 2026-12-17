
FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:2cde93313efbb96fd2db4c101daef5d16a4792ce2cf554dd0e3ad3284477753f

# set version label
# The JAR is not versioned. VERSION is the wrapper tag used for tracking only.
ARG VERSION
USER root

# environment variables.
ENV HOME=/config

RUN \
  echo "**** download jdownloader ****" && \
  mkdir -p \
    /app/jdownloader && \
  curl -fsSL -o \
    /app/jdownloader/JDownloader.jar \
    "https://installer.jdownloader.org/JDownloader.jar" && \
  echo "**** set permissions ****" && \
  chown -R root:root \
    /app/jdownloader && \
  chmod -R a+rX \
    /app/jdownloader && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/*

# copy files
USER apps
COPY --chmod=0755 . /


# ports and volumes
VOLUME /config
WORKDIR /config
ENTRYPOINT ["/start.sh"]

HEALTHCHECK --interval=10s --timeout=5s --start-period=15s --retries=3 \
  CMD ["/bin/sh", "-c", "pgrep -f '[J]Downloader.jar' > /dev/null || exit 1"]
