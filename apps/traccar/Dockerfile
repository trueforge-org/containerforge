FROM ghcr.io/trueforge-org/java25:25.0.1@sha256:e02c02aba0089de05f9edda42f47f6c082aa46a0f3c25bd8b5e743034048a021

# set version label
ARG VERSION
USER root

RUN \
  echo "**** install tools ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    curl \
    unzip && \
  echo "**** fetch traccar ****" && \
  mkdir -p \
    /app/traccar && \
  curl -fL -o \
    /tmp/traccar.zip \
    "https://github.com/traccar/traccar/releases/download/v${VERSION}/traccar-other-${VERSION}.zip" && \
  unzip -q \
    /tmp/traccar.zip -d \
    /app/traccar && \
  chmod -R 0755 /app/traccar && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/* \
    $HOME/.cache && \
  rm -rf /var/lib/apt/lists/*

# copy local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 8082
VOLUME /config

WORKDIR /config

CMD ["/start.sh"]
