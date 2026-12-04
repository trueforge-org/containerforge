FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV NODE_ENV=production \
  HOME=/tmp \
  NPM_CONFIG_CACHE=/tmp/.npm

# UNVERIFIED: the plan's Express `app.js` launch and engines.node 14 must be checked against the v3.39.1 package.json
# (the upstream README describes a Next.js app). Chromium is not installed, so PDF export is off.
RUN echo "**** install dillinger ****" && \
  mkdir -p /app/dillinger && \
  curl -fL "https://github.com/joemccann/dillinger/archive/refs/tags/v${VERSION}.tar.gz" | \
    tar xz -C /app/dillinger --strip-components=1 && \
  echo "**** stage default configs for seeding ****" && \
  mkdir -p /usr/share/dillinger-defaults && \
  mv /app/dillinger/configs /usr/share/dillinger-defaults/configs && \
  ln -s /config/configs /app/dillinger/configs && \
  cd /app/dillinger && \
  PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true npm install --omit=dev && \
  sed -i "s|require('buffer').SlowBuffer;|require('buffer').Buffer;|" /app/dillinger/node_modules/buffer-equal-constant-time/index.js && \
  node -e "require('/app/dillinger/node_modules/buffer-equal-constant-time')" && \
  npm cache clean --force && \
  mkdir -p /usr/share/licenses/dillinger && \
  install -D /app/dillinger/LICENSE /usr/share/licenses/dillinger/LICENSE && \
  chown -R apps:apps /app/dillinger && \
  chmod -R 755 /app/dillinger && \
  rm -rf /tmp/* /tmp/.npm

USER apps
COPY --chmod=0755 . /

ENV PORT=8080 \
  BIND_ADDRESS=0.0.0.0

EXPOSE 8080
VOLUME /config
WORKDIR /app/dillinger
