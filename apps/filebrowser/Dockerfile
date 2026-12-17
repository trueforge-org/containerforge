FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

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
