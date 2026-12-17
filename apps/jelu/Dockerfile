
FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:2cde93313efbb96fd2db4c101daef5d16a4792ce2cf554dd0e3ad3284477753f

ARG VERSION

ENV JELU_DATABASE_PATH=/config/database/ \
    JELU_FILES_IMAGES=/config/files/images/ \
    JELU_FILES_IMPORTS=/config/files/imports/ \
    HOME=/config

USER root

# download jelu jar and license
RUN mkdir -p /app /usr/share/licenses/jelu \
 && curl -fsSL -o /app/jelu.jar \
      "https://github.com/bayang/jelu/releases/download/v${VERSION}/jelu-${VERSION}.jar" \
 && curl -fsSL -o /usr/share/licenses/jelu/LICENSE \
      "https://raw.githubusercontent.com/bayang/jelu/v${VERSION}/LICENSE" \
 && chown -R root:root /app /usr/share/licenses/jelu \
 && chmod -R 755 /app /usr/share/licenses/jelu \
 && rm -rf /tmp/*

# run as 568
USER apps
COPY --chmod=0755 . /

EXPOSE 11111
VOLUME /config
