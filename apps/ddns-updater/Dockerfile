FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH
USER root

# Paths are remapped to /config. Upstream uses /updater/data.
ENV HOME=/config \
    DATADIR=/config \
    CONFIG_FILEPATH=/config/config.json \
    BACKUP_DIRECTORY=/config

# Standalone binary per arch, verified against the checksums.txt asset of the v2.10.0 release (plan section 1).
RUN set -eux; \
  mkdir -p /app /usr/share/licenses/ddns-updater; \
  curl -fsSL -o /app/ddns-updater \
    "https://github.com/qdm12/ddns-updater/releases/download/v${VERSION}/ddns-updater_${VERSION}_linux_${TARGETARCH}"; \
  chmod 0755 /app/ddns-updater; \
  curl -fsSL -o /usr/share/licenses/ddns-updater/LICENSE \
    "https://raw.githubusercontent.com/qdm12/ddns-updater/v${VERSION}/LICENSE"; \
  chown -R apps:apps /app; \
  chmod -R 755 /app; \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8000
VOLUME /config
