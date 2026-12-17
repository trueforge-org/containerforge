
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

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
