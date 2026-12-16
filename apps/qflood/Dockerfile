FROM ghcr.io/trueforge-org/qbittorrent:5.3.1@sha256:80e0ecf4456f210745f1b9e9386fe8a2d79de63598143788811474401e2a31a2

ARG TARGETARCH
ARG VERSION
ARG FLOOD_VERSION

USER root
WORKDIR /app

EXPOSE 3000 8080 6881

# Install Flood next to qBittorrent. Upstream publishes no checksums for the release binaries.
RUN set -eux; \
    FLOODARCH="${TARGETARCH/amd64/x64}"; \
    curl -fsSL "https://github.com/jesec/flood/releases/download/v${FLOOD_VERSION}/flood-linux-${FLOODARCH}" -o /app/flood; \
    chown root:root /app/flood; \
    chmod 755 /app/flood

USER apps
COPY --chmod=0755 . /
WORKDIR /config
