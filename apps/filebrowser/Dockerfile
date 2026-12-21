FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config
ENV FILEBROWSER_CONFIG=/config/config.yaml

RUN set -eux; \
  apt-get update; \
  apt-get install -y --no-install-recommends ffmpeg; \
  rm -rf /var/lib/apt/lists/*; \
  base="https://github.com/gtsteffaniak/filebrowser/releases/download/v${VERSION}-stable"; \
  curl -fsSL -o /app/filebrowser "${base}/linux-${TARGETARCH}-filebrowser"; \
  chmod 755 /app/filebrowser; \
  chown apps:apps /app/filebrowser; \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config
VOLUME /data
