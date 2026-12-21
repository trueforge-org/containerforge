FROM ghcr.io/trueforge-org/ubuntu:26.4@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG TARGETARCH
ARG VENDOR
ARG VERSION

USER root
WORKDIR /app

EXPOSE 3000 4500

# Install Flood from npm onto the base image's Node, which has full ICU.
# The pkg-built release binary embeds a small-icu Node without Intl.Segmenter and crashes.
RUN npm install --prefix /app --cache /tmp/npm-cache --omit=dev --no-audit --no-fund "flood@${VERSION}" && \
    ln -s /app/node_modules/flood/dist/index.js /app/flood && \
    chmod 755 /app/node_modules/flood/dist/index.js && \
    rm -rf /tmp/npm-cache && \
    /app/flood --version


USER apps
COPY --chmod=0755 . /
WORKDIR /config
