FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH

USER root

# The release tarball is checked against the release checksum file before the binary is installed.
RUN echo "*** Installing mc-router ${VERSION} ***" && \
  mkdir -p /tmp/mc-router && \
  cd /tmp/mc-router && \
  curl -fLO "https://github.com/itzg/mc-router/releases/download/v${VERSION}/mc-router_${VERSION}_linux_${TARGETARCH}.tar.gz" && \
  curl -fLO "https://github.com/itzg/mc-router/releases/download/v${VERSION}/mc-router_${VERSION}_checksums.txt" && \
  grep -F "mc-router_${VERSION}_linux_${TARGETARCH}.tar.gz" "mc-router_${VERSION}_checksums.txt" | sha256sum -c - && \
  tar xzf "mc-router_${VERSION}_linux_${TARGETARCH}.tar.gz" mc-router LICENSE.txt && \
  install -d /app /usr/share/licenses/minecraft-router && \
  install -m 0755 mc-router /app/mc-router && \
  install -m 0644 LICENSE.txt /usr/share/licenses/minecraft-router/LICENSE && \
  cd / && \
  rm -rf /tmp/mc-router

ENV HOME=/config

USER apps
COPY --chmod=0755 . /

EXPOSE 25565

VOLUME /config
