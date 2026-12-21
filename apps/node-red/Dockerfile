FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
USER root

# npm cache goes to /tmp, also for palette installs at runtime (never /config or /app).
ENV HOME=/config \
  NPM_CONFIG_CACHE=/tmp/npm-cache

RUN echo "*** Installing Node-RED ***" && \
  npm install --prefix /app --omit=dev --no-audit --no-fund "node-red@${VERSION}" && \
  echo "*** Installing license ***" && \
  mkdir -p /usr/share/licenses/node-red && \
  cp /app/node_modules/node-red/LICENSE /usr/share/licenses/node-red/LICENSE && \
  echo "*** Cleaning Up ***" && \
  npm cache clean --force && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 1880

VOLUME /config

CMD ["/start.sh"]
