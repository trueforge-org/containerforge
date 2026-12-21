FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

# UNVERIFIED: Strapi 5.64 needs Node 22 to 26. Check `node -v` in this base before relying on it.
ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  npm_config_cache=/tmp/npm-cache

# The project is scaffolded and built at image build time. start.sh copies it to /config/app on first start.
# UNVERIFIED: create-strapi flags for a non-interactive scaffold on 5.64, confirm against the CLI.
RUN echo "*** Installing build packages ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    python3 \
    python-is-python3 && \
  echo "*** Scaffolding Strapi ${VERSION} ***" && \
  npx --yes create-strapi@${VERSION} /app/strapi \
    --skip-cloud \
    --no-run \
    --use-npm && \
  cd /app/strapi && \
  npm run build && \
  echo "*** Saving license ***" && \
  mkdir -p /usr/share/licenses/strapi && \
  cp /app/strapi/node_modules/@strapi/strapi/LICENSE /usr/share/licenses/strapi/LICENSE && \
  echo "*** Cleaning Up ***" && \
  npm cache clean --force && \
  apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false \
    build-essential python3 python-is-python3 && \
  apt-get autoremove -y && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/* && \
  # libatomic1 is pulled in as a transitive build dep and removed by the purge above; \
  # install it after cleanup so it survives for the Node runtime. \
  apt-get update && \
  apt-get install -y --no-install-recommends libatomic1 && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/* && \
  chown -R apps:apps /app/strapi && \
  chmod -R 755 /app/strapi

ENV \
  NODE_ENV=production \
  HOST=0.0.0.0 \
  PORT=1337

USER apps
COPY --chmod=0755 . /

EXPOSE 1337

VOLUME /config

WORKDIR /config
