# Stage 1: build Notea from its release tag. Upstream publishes no binaries or checksums (UNVERIFIED).
FROM ghcr.io/trueforge-org/python:3.15.2 AS notea

ARG VERSION
ARG TARGETARCH
# Next 12 crashes on the base image's Node 26 (bundled jsonwebtoken fails at build time), so build and run on Node 16, the line upstream builds with.
ARG NODE_VERSION=16.20.2
# Upstream ships a Yarn classic (v1) lockfile; the Node tarball does not include yarn.
ARG YARN_VERSION=1.22.22
USER root

ENV NEXT_TELEMETRY_DISABLED=1 \
  YARN_CACHE_FOLDER=/tmp/yarn

RUN \
  echo "**** build notea ${VERSION} ****" && \
  case "${TARGETARCH}" in amd64) node_arch=x64 ;; arm64) node_arch=arm64 ;; *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; esac && \
  mkdir -p /src /out/notea /out/licenses /usr/local/node16 && \
  cd /tmp && \
  curl -fsSLO "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${node_arch}.tar.gz" && \
  curl -fsSLO "https://nodejs.org/dist/v${NODE_VERSION}/SHASUMS256.txt" && \
  grep " node-v${NODE_VERSION}-linux-${node_arch}.tar.gz\$" SHASUMS256.txt | sha256sum -c - && \
  tar xzf "node-v${NODE_VERSION}-linux-${node_arch}.tar.gz" -C /usr/local/node16 --strip-components=1 --no-same-owner && \
  curl -fsSL -o /tmp/notea.tar.gz \
    "https://github.com/QingWei-Li/notea/archive/refs/tags/v${VERSION}.tar.gz" && \
  tar xzf /tmp/notea.tar.gz -C /src --strip-components=1 && \
  rm /tmp/notea.tar.gz && \
  cd /src && \
  export PATH="/usr/local/node16/bin:${PATH}" && \
  node --version && \
  npm install -g --no-audit --no-fund "yarn@${YARN_VERSION}" && \
  yarn --version && \
  yarn install --frozen-lockfile && \
  yarn build && \
  cp -r public .next node_modules package.json /out/notea/ && \
  cp -r scripts /out/notea/ && \
  (cp /src/next.config.* /out/notea/ 2>/dev/null || true) && \
  cp LICENSE /out/licenses/notea-LICENSE && \
  rm -rf /tmp/*

# Stage 2: build MinIO from its last source tag. Release binaries are no longer served (410 Gone).
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS minio

ARG MINIO_VERSION
USER root

RUN \
  echo "**** build minio ${MINIO_VERSION} ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    golang-go && \
  go version && \
  mkdir -p /src /out/licenses && \
  curl -fsSL -o /tmp/minio.tar.gz \
    "https://github.com/minio/minio/archive/refs/tags/${MINIO_VERSION}.tar.gz" && \
  tar xzf /tmp/minio.tar.gz -C /src --strip-components=1 && \
  rm /tmp/minio.tar.gz && \
  cd /src && \
  CGO_ENABLED=0 GOCACHE=/tmp/gocache GOPATH=/tmp/gopath GOFLAGS=-trimpath \
    go build -o /out/minio . && \
  cp LICENSE /out/licenses/minio-LICENSE && \
  (cp NOTICE /out/licenses/minio-NOTICE 2>/dev/null || true) && \
  rm -rf /tmp/* /var/lib/apt/lists/*

# Final stage
FROM ghcr.io/trueforge-org/python:3.15.2

ARG VERSION
ARG MINIO_VERSION
USER root

COPY --from=notea /out/notea /app/notea
COPY --from=notea /out/licenses/ /usr/share/licenses/notea/
COPY --from=notea /usr/local/node16 /usr/local/node16
COPY --from=minio /out/minio /usr/local/bin/minio
COPY --from=minio /out/licenses/ /usr/share/licenses/minio/

# Next writes its build cache under .next/cache, which must not live in the read-only /app.
RUN \
  rm -rf /app/notea/.next/cache && \
  ln -s /tmp/next-cache /app/notea/.next/cache && \
  ln -s /tmp/notea-logs /app/notea/logs && \
  chmod -R a+rX /app

ENV HOME=/tmp/home \
  PATH=/usr/local/node16/bin:${PATH} \
  NODE_ENV=production \
  NEXT_TELEMETRY_DISABLED=1 \
  CONFIG_FILE=/config/notea.yml

USER apps
COPY --chmod=0755 . /

EXPOSE 3000 9000

VOLUME /config

WORKDIR /app/notea

CMD ["/start.sh"]
