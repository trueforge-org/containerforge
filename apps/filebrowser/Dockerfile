FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config
ENV FILEBROWSER_CONFIG=/config/config.yaml
ENV FILEBROWSER_FFMPEG_PATH=/usr/local/bin/

RUN set -eux; \
  base="https://github.com/gtsteffaniak/filebrowser/releases/download/v${VERSION}-stable"; \
  curl -fsSL -o /app/filebrowser "${base}/linux-${TARGETARCH}-filebrowser"; \
  chmod 755 /app/filebrowser; \
  chown apps:apps /app/filebrowser; \
  rm -rf /tmp/*

COPY --from=gtstef/ffmpeg:9.1@sha256:fe92210333de5ed8bebc995b711c1e3897b86f6b665f352de290261dc21b4ed5 /ffmpeg /ffprobe /usr/local/bin/

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config
VOLUME /data
