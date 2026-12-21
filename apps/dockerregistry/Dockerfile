
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  OTEL_TRACES_EXPORTER=none

RUN \
  echo "**** download docker registry ****" && \
  curl -fsSL -o /tmp/registry.tar.gz \
    "https://github.com/distribution/distribution/releases/download/${VERSION}/registry_${VERSION#v}_linux_${TARGETARCH}.tar.gz" && \
  curl -fsSL -o /tmp/registry.tar.gz.sha256 \
    "https://github.com/distribution/distribution/releases/download/${VERSION}/registry_${VERSION#v}_linux_${TARGETARCH}.tar.gz.sha256" && \
  echo "$(cat /tmp/registry.tar.gz.sha256)  /tmp/registry.tar.gz" | sha256sum -c - && \
  tar xzf /tmp/registry.tar.gz -C /tmp registry && \
  install -m 0755 /tmp/registry /app/registry && \
  echo "**** cleanup ****" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -f /tmp/registry.tar.gz /tmp/registry.tar.gz.sha256 /tmp/registry

# copy local files
USER apps
COPY --chmod=0755 . /

EXPOSE 5000

VOLUME /config
