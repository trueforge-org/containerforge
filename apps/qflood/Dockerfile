FROM ghcr.io/trueforge-org/qbittorrent:5.3.2@sha256:30e4d9a484451ed976419deb998913a7b8c81e7adbdd41073715926254ef58ea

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
