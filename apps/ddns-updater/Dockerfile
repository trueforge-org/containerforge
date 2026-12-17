FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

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
