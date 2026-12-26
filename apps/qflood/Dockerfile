FROM ghcr.io/trueforge-org/qbittorrent:5.3.2@sha256:51c0b31affd2b71ae9d926a64bacee980ec03374c2577e3c1c40bd2b917bfeca

ARG TARGETARCH
ARG VERSION
ARG FLOOD_VERSION

USER root
WORKDIR /app

EXPOSE 3000 8080 6881

# Install Flood next to qBittorrent, from npm onto the base image's Node, which has full ICU.
# The pkg-built release binary embeds a small-icu Node without Intl.Segmenter and crashes.
RUN npm install --prefix /app --cache /tmp/npm-cache --omit=dev --no-audit --no-fund "flood@${FLOOD_VERSION}" && \
    ln -s /app/node_modules/flood/dist/index.js /app/flood && \
    chmod 755 /app/node_modules/flood/dist/index.js && \
    rm -rf /tmp/npm-cache && \
    /app/flood --version

USER apps
COPY --chmod=0755 . /
WORKDIR /config
