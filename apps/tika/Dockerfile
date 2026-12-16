FROM ghcr.io/trueforge-org/java21:21.0.8@sha256:5651f46cebe5a42ff069da176dd7ab50f6b050169493fe06ebc1be2fe81cd15e

ARG VERSION
USER root
WORKDIR /app

ENV TIKA_VERSION=${VERSION}

# Since Tika 4 the server ships as a zip: a thin jar whose manifest Class-Path points at lib/, plus plugins/.
# Verify the zip against the .sha512 that Apache publishes.
RUN set -eux; \
  mkdir -p /app/bin /tika-extras /tmp/tika; \
  curl -fsSL -o /tmp/tika-server.zip \
    "https://archive.apache.org/dist/tika/${VERSION}/tika-server-standard-${VERSION}.zip"; \
  curl -fsSL -o /tmp/tika-server.zip.sha512 \
    "https://archive.apache.org/dist/tika/${VERSION}/tika-server-standard-${VERSION}.zip.sha512"; \
  echo "$(cut -d' ' -f1 /tmp/tika-server.zip.sha512)  /tmp/tika-server.zip" | sha512sum -c -; \
  unzip -q /tmp/tika-server.zip -d /tmp/tika; \
  mv "/tmp/tika/tika-server-standard-${VERSION}.jar" /app/bin/tika-server.jar; \
  mv /tmp/tika/lib /tmp/tika/plugins /app/bin/; \
  rm -rf /tmp/tika /tmp/tika-server.zip /tmp/tika-server.zip.sha512

RUN set -eux; \
  chmod -R 755 /app /tika-extras; \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 9998
WORKDIR /app
