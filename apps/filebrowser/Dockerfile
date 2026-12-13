FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config
ENV FILEBROWSER_CONFIG=/config/config.yaml

RUN set -eux; \
  apt-get update; \
  apt-get install -y --no-install-recommends ffmpeg=7:8.0.1-3ubuntu2; \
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
