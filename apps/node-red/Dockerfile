FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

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
