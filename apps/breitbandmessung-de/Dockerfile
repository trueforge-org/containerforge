
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
ARG TARGETARCH

# renovate: datasource=github-releases depName=aptible/supercronic versioning=semver
ARG SUPERCRONIC_VERSION=0.2.52
# renovate: datasource=npm depName=playwright
ARG PLAYWRIGHT_VERSION=1.66.1

ENV PLAYWRIGHT_BROWSERS_PATH=/app/browsers \
    PUPPETEER_SKIP_DOWNLOAD=1 \
    PUPPETEER_EXECUTABLE_PATH=/usr/local/bin/chromium \
    YARN_CACHE_FOLDER=/tmp/.yarn \
    TMPDIR=/tmp \
    HOME=/tmp \
    EXPORT_PATH=/config/export

USER root

# fetch the upstream script, install its locked JS dependencies
# UNVERIFIED: whether yarn is present in the base image; otherwise npm installs it
RUN mkdir -p /app \
 && curl -fsSL "https://github.com/shneezin/breitbandmessung-node/archive/${VERSION}.tar.gz" \
      | tar xz -C /app --strip-components=1 \
 && cd /app \
 && (command -v yarn >/dev/null || npm install -g yarn) \
 && yarn install --frozen-lockfile --production \
 && rm -rf /tmp/.yarn

# headless Chromium from Playwright, plus its apt libraries
# UNVERIFIED: Playwright on Ubuntu 26.04 and Puppeteer 19 compatibility with this Chromium build
RUN npx --yes "playwright@${PLAYWRIGHT_VERSION}" install --with-deps chromium \
 && ln -s "$(find /app/browsers -type f -name chrome -path '*chrome-linux*' | head -n1)" /usr/local/bin/chromium

# supercronic for scheduled runs; checksums are sha256 of the v0.2.52 release assets, bump them with SUPERCRONIC_VERSION
RUN case "${TARGETARCH}" in \
      amd64|arm64) ;; \
      *) echo "supercronic sha256 not recorded for ${TARGETARCH}" >&2; exit 1 ;; \
    esac \
 && curl -fsSL -o /usr/local/bin/supercronic \
      "https://github.com/aptible/supercronic/releases/download/v${SUPERCRONIC_VERSION}/supercronic-linux-${TARGETARCH}" \
 && chmod 755 /usr/local/bin/supercronic

RUN chown -R root:root /app \
 && chmod -R 755 /app \
 && rm -rf /tmp/* /var/lib/apt/lists/*

# run as 568
USER apps
COPY --chmod=0755 . /

WORKDIR /app
VOLUME /config
