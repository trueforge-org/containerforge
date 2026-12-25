FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

# set version label
ARG VERSION
USER root

# apps/python was removed from this repo (apps/budge still pulls this image).
ENV HOME=/config \
    NODE_ENV=production \
    npm_config_cache=/tmp/.npm

# No upstream checksum for the source archive (HTTPS only).
RUN \
  echo "**** install posterr ****" && \
  mkdir -p /app/posterr /usr/share/licenses/posterr && \
  curl -fsSL -o /tmp/posterr.tar.gz "https://github.com/petersem/posterr/archive/refs/tags/v${VERSION}.tar.gz" && \
  tar xzf /tmp/posterr.tar.gz -C /app/posterr --strip-components=1 && \
  grep -q "\"version\": \"${VERSION}\"" /app/posterr/package.json && \
  cd /app/posterr && \
  npm ci --omit=dev && \
  if [ -d public/custom ]; then mv public/custom /app/posterr-custom.default; else mkdir -p /app/posterr-custom.default; fi && \
  rm -rf config saved && \
  ln -s /config/config config && \
  ln -s /tmp/saved saved && \
  ln -s /config/custom public/custom && \
  cp LICENSE /usr/share/licenses/posterr/ && \
  npm cache clean --force && \
  rm -rf /tmp/* /root/.npm && \
  chown -R root:root /app/posterr && \
  chmod -R a+rX,go-w /app/posterr

COPY --chmod=0755 . /

EXPOSE 3000
WORKDIR /app/posterr
VOLUME /config

USER apps
