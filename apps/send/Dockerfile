
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# caches and tool config go to /tmp, never /config or /app
ENV npm_config_cache=/tmp/npm-cache \
    PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true \
    XDG_CONFIG_HOME=/tmp/config

RUN \
  echo "**** fetch send ${VERSION} ****" && \
  mkdir -p /app/send && \
  curl -fL -o /tmp/send.tar.gz \
    "https://gitlab.com/timvisee/send/-/archive/v${VERSION}/send-v${VERSION}.tar.gz" && \
  tar xzf /tmp/send.tar.gz -C /app/send --strip-components=1 && \
  echo "**** build send ****" && \
  cd /app/send && \
  npm ci && \
  npm run build && \
  npm prune --omit=dev && \
  ln -fs dist/version.json /app/send/version.json && \
  install -Dm0644 /app/send/LICENSE /usr/share/licenses/send/LICENSE && \
  npm cache clean --force && \
  rm -rf \
    /tmp/* \
    $HOME/.cache

# add local files
USER apps
COPY --chmod=0755 . /

ENV PORT=1443 \
    NODE_ENV=production

EXPOSE 1443
VOLUME /config
WORKDIR /app/send
