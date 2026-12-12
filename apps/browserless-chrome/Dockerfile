
# UNVERIFIED: Node >=24 is required by upstream package.json engines; confirm the node version in this base before the first build.
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# UNVERIFIED: apt package list and the Chromium runtime libraries needed by the bundled browser.
# Check against the base first; an alternative is `npx playwright install-deps chromium`.
RUN \
  echo "**** install browser runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    fonts-liberation \
    fonts-noto-color-emoji \
    libnss3 \
    libgbm1 \
    libasound2t64 \
    libatk-bridge2.0-0t64 \
    libgtk-3-0t64 \
    libxss1 \
    xvfb && \
  echo "**** fetch browserless ****" && \
  mkdir -p /app && \
  curl -fsSL -o \
    /tmp/browserless.tar.gz \
    "https://github.com/browserless/browserless/archive/refs/tags/v${VERSION}.tar.gz" && \
  # UNVERIFIED: no checksum is published upstream for the source tarball.
  tar xzf \
    /tmp/browserless.tar.gz -C \
    /app --strip-components=1 && \
  echo "**** build and install bundled browsers ****" && \
  cd /app && \
  # UNVERIFIED: script names (build, install:browsers) per upstream package.json; confirm on first build.
  npm_config_cache=/tmp/npm npm ci && \
  npm run build && \
  # Playwright's msedge installer exits on Linux arm64 (CI run 46736623045), and Edge is amd64-only upstream,
  # so only install msedge on amd64. Other arches get the same browsers as install:browsers minus msedge.
  if [ "${TARGETARCH}" = "amd64" ]; then \
    PLAYWRIGHT_BROWSERS_PATH=/app/browsers npm run install:browsers; \
  else \
    PLAYWRIGHT_BROWSERS_PATH=/app/browsers node node_modules/playwright-core/cli.js install chromium firefox webkit; \
  fi && \
  if [ "${TARGETARCH}" = "amd64" ]; then \
    echo "**** install google chrome stable (ChromeCDP routes need /usr/bin/google-chrome-stable) ****" && \
    curl -fsSL -o /tmp/google-chrome-stable.deb \
      "https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb" && \
    apt-get install -y /tmp/google-chrome-stable.deb && \
    rm -f /tmp/google-chrome-stable.deb && \
    google-chrome-stable --version; \
  fi && \
  npm_config_cache=/tmp/npm npm prune --omit=dev && \
  echo "**** license ****" && \
  mkdir -p /usr/share/licenses/browserless-chrome && \
  cp /app/LICENSE /usr/share/licenses/browserless-chrome/LICENSE && \
  chown -R apps:apps /app && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/* \
    /root/.npm \
    /var/lib/apt/lists/*

ENV \
  HOME=/config \
  HOST=0.0.0.0 \
  PORT=3000 \
  PLAYWRIGHT_BROWSERS_PATH=/app/browsers \
  XDG_CACHE_HOME=/tmp/.cache

# copy local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 3000
VOLUME /config

WORKDIR /config
