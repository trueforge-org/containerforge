
FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:7c99cf35f417064220c29ac23926f1bb85b18754af01b1fbdf9606ac17de487a

ARG VERSION

ENV JELU_DATABASE_PATH=/config/database/ \
    JELU_FILES_IMAGES=/config/files/images/ \
    JELU_FILES_IMPORTS=/config/files/imports/ \
    HOME=/config

USER root

# download jelu jar and license, verify the jar checksum
# refresh the sha256 on every VERSION bump
RUN mkdir -p /app /usr/share/licenses/jelu \
 && curl -fsSL -o /app/jelu.jar \
      "https://github.com/bayang/jelu/releases/download/v${VERSION}/jelu-${VERSION}.jar" \
 && echo "ed86dd43e0ec7bdd500d7eac357da98e5c45f123d64d135635f9bae29faf200c  /app/jelu.jar" | sha256sum -c - \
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
