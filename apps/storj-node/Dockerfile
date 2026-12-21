FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config

RUN echo "*** Installing storj storagenode and identity ***" && \
  base="https://github.com/storj/storj/releases/download/v${VERSION}" && \
  for bin in storagenode identity; do \
    curl -fsSL -o "/tmp/${bin}.zip" "${base}/${bin}_linux_${TARGETARCH}.zip" && \
    unzip -o "/tmp/${bin}.zip" -d /app && \
    rm "/tmp/${bin}.zip"; \
  done && \
  chmod 0755 /app/storagenode /app/identity && \
  echo "*** Installing license ***" && \
  mkdir -p /usr/share/licenses/storj-node && \
  curl -fsSL -o /usr/share/licenses/storj-node/LICENSE \
    "https://raw.githubusercontent.com/storj/storj/v${VERSION}/LICENSE" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 28967/tcp 28967/udp 14002/tcp

VOLUME /config
WORKDIR /config
