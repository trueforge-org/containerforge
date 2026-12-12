FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS build

ARG VERSION
ARG SERPBEAR_SHA256
ARG NODE_VERSION
ARG NODE_SHA256_X64
ARG NODE_SHA256_ARM64
ARG TARGETARCH
USER root

# Node 24 LTS, pinned and checked against the upstream SHASUMS. The base image's Node 26 dropped
# buffer.SlowBuffer, which breaks the jsonwebtoken bundled with Next.js. Caches go to /tmp.
ENV \
  HOME=/tmp \
  NEXT_TELEMETRY_DISABLED=1 \
  npm_config_cache=/tmp/npm \
  PATH=/opt/node/bin:${PATH}

RUN echo "*** Installing Node ${NODE_VERSION} ***" && \
  case "${TARGETARCH}" in \
    amd64) NODE_ARCH=x64; NODE_SHA256="${NODE_SHA256_X64}" ;; \
    arm64) NODE_ARCH=arm64; NODE_SHA256="${NODE_SHA256_ARM64}" ;; \
    *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o \
    /tmp/node.tar.xz \
    "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${NODE_ARCH}.tar.xz" && \
  echo "${NODE_SHA256}  /tmp/node.tar.xz" > /tmp/node.sha256 && \
  sha256sum -c /tmp/node.sha256 && \
  mkdir -p /opt/node && \
  tar -xJf /tmp/node.tar.xz -C /opt/node --strip-components=1 --no-same-owner && \
  rm /tmp/node.tar.xz && \
  /opt/node/bin/node --version

RUN echo "*** Downloading SerpBear ${VERSION} ***" && \
  mkdir -p /build/serpbear && \
  curl -fsSL -o \
    /tmp/serpbear.tar.gz \
    "https://github.com/towfiqi/serpbear/archive/refs/tags/v${VERSION}.tar.gz" && \
  echo "${SERPBEAR_SHA256}  /tmp/serpbear.tar.gz" | sha256sum -c - && \
  tar xzf \
    /tmp/serpbear.tar.gz -C \
    /build/serpbear --strip-components=1 && \
  rm /tmp/serpbear.tar.gz && \
  echo "*** Building SerpBear ***" && \
  cd /build/serpbear && \
  rm -rf data __tests__ __mocks__ && \
  npm ci && \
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
  npx concurrently --version && \
  npx sequelize-cli --version && \
  node -e "['croner','cryptr','dotenv','@googleapis/searchconsole','@isaacs/ttlcache'].forEach(m=>require(m))" && \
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
