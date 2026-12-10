FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV NODE_ENV=production \
  HOME=/tmp \
  NPM_CONFIG_CACHE=/tmp/.npm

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
HEALTHCHECK CMD ["/healthcheck.sh"]

ENV PORT=8080 \
  BIND_ADDRESS=0.0.0.0

EXPOSE 8080
VOLUME /config
WORKDIR /app/dillinger
