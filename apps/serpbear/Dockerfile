FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS build

ARG VERSION
ARG NODE_VERSION
ARG TARGETARCH
USER root

# Node is pinned by NODE_VERSION, separately from the base image's Node. Caches go to /tmp.
ENV \
  HOME=/tmp \
  NEXT_TELEMETRY_DISABLED=1 \
  npm_config_cache=/tmp/npm \
  PATH=/opt/node/bin:${PATH}

RUN echo "*** Installing Node ${NODE_VERSION} ***" && \
  case "${TARGETARCH}" in \
    amd64) NODE_ARCH=x64 ;; \
    arm64) NODE_ARCH=arm64 ;; \
    *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o \
    /tmp/node.tar.xz \
    "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${NODE_ARCH}.tar.xz" && \
  mkdir -p /opt/node && \
  tar -xJf /tmp/node.tar.xz -C /opt/node --strip-components=1 --no-same-owner && \
  rm /tmp/node.tar.xz && \
  /opt/node/bin/node --version

# Node 26 removed buffer.SlowBuffer, which the jsonwebtoken bundled with Next.js 12 reads on load.
# The sed makes it fall back to Buffer.
RUN echo "*** Downloading SerpBear ${VERSION} ***" && \
  mkdir -p /build/serpbear && \
  curl -fsSL -o \
    /tmp/serpbear.tar.gz \
    "https://github.com/towfiqi/serpbear/archive/refs/tags/v${VERSION}.tar.gz" && \
  tar xzf \
    /tmp/serpbear.tar.gz -C \
    /build/serpbear --strip-components=1 && \
  rm /tmp/serpbear.tar.gz && \
  echo "*** Building SerpBear ***" && \
  cd /build/serpbear && \
  rm -rf data __tests__ __mocks__ && \
  npm ci && \
  sed -i 's/\.SlowBuffer;e\.exports=bufferEq/.SlowBuffer||n;e.exports=bufferEq/' \
    node_modules/next/dist/compiled/jsonwebtoken/index.js && \
  npm run build && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/*

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION
USER root

ENV \
  NODE_ENV=production \
  NEXT_TELEMETRY_DISABLED=1 \
  HOME=/tmp \
  npm_config_cache=/tmp/npm \
  PATH=/opt/node/bin:${PATH}

# Same pinned Node as the build stage, so the runtime matches what was built.
COPY --from=build /opt/node /opt/node

# Next.js standalone output, then the static assets and the runtime files upstream copies.
COPY --from=build /build/serpbear/.next/standalone/ /app/
COPY --from=build /build/serpbear/.next/static /app/.next/static
COPY --from=build /build/serpbear/public /app/public
COPY --from=build /build/serpbear/node_modules/@babel/runtime /app/node_modules/@babel/runtime
COPY --from=build /build/serpbear/cron.js /app/cron.js
COPY --from=build /build/serpbear/email /app/email
COPY --from=build /build/serpbear/database /app/database
COPY --from=build /build/serpbear/.sequelizerc /app/.sequelizerc
COPY --from=build /build/serpbear/entrypoint.sh /app/entrypoint.sh

# Runtime npm packages, pinned to the versions the upstream Dockerfile installs.
# The upstream image runs `npx sequelize-cli` and `npx concurrently` from /app.
# This install also replaces the patched next, so the SlowBuffer patch is applied again.
RUN echo "*** Installing runtime packages ***" && \
  cd /app && \
  rm -f package.json && \
  npm init -y && \
  npm install --no-package-lock \
    croner@9.0.0 \
    cryptr@6.4.0 \
    dotenv@16.0.3 \
    @googleapis/searchconsole@1.0.5 \
    sequelize-cli@6.6.5 \
    concurrently@7.6.0 \
    @isaacs/ttlcache@1.4.1 && \
  sed -i 's/\.SlowBuffer;e\.exports=bufferEq/.SlowBuffer||n;e.exports=bufferEq/' \
    node_modules/next/dist/compiled/jsonwebtoken/index.js && \
  npx concurrently --version && \
  npx sequelize-cli --version && \
  node -e "['croner','cryptr','dotenv','@googleapis/searchconsole','@isaacs/ttlcache','next/dist/compiled/jsonwebtoken'].forEach(m=>require(m))" && \
  echo "*** Redirecting data to /config ***" && \
  rm -rf /app/data && \
  ln -s /config/data /app/data && \
  echo "*** Setting permissions ***" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  npm cache clean --force && \
  rm -rf /tmp/* /root/.npm

USER apps
COPY --chmod=0755 . /

WORKDIR /app

EXPOSE 3000

VOLUME /config
