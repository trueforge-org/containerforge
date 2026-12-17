FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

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
