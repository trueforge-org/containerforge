FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config

RUN set -eux; \
  mkdir -p /usr/share/licenses/filebrowser; \
  base="https://github.com/filebrowser/filebrowser/releases/download/v${VERSION}"; \
  curl -fsSL -o "/tmp/linux-${TARGETARCH}-filebrowser.tar.gz" "${base}/linux-${TARGETARCH}-filebrowser.tar.gz"; \
  curl -fsSL -o /tmp/checksums.txt "${base}/filebrowser_${VERSION}_checksums.txt"; \
  (cd /tmp && grep " linux-${TARGETARCH}-filebrowser.tar.gz\$" checksums.txt | sha256sum -c -); \
  tar -xzf "/tmp/linux-${TARGETARCH}-filebrowser.tar.gz" -C /app filebrowser; \
  tar -xzf "/tmp/linux-${TARGETARCH}-filebrowser.tar.gz" -C /usr/share/licenses/filebrowser LICENSE README.md; \
  chown -R apps:apps /app; chmod -R 755 /app; \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config
VOLUME /data
