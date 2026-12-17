# Stage 1: build Notea from its release tag. Upstream publishes no binaries or checksums (UNVERIFIED).
# Node 26 (in the python base) breaks the old Next.js build (jsonwebtoken / Buffer.SlowBuffer removed),
# so Node 18 is installed for building (notea's minio SDK requires node <=18).
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS notea

ARG VERSION
ARG NODE_VERSION
ARG TARGETARCH
USER root

ENV NEXT_TELEMETRY_DISABLED=1 \
  NODE_OPTIONS=--openssl-legacy-provider \
  YARN_CACHE_FOLDER=/tmp/yarn

RUN \
  echo "**** installing Node ${NODE_VERSION} for notea build ****" && \
  case "${TARGETARCH}" in \
    amd64) NODE_ARCH=x64 ;; \
    arm64) NODE_ARCH=arm64 ;; \
    *) echo "unsupported arch: ${TARGETARCH}" && exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/node.tar.xz "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${NODE_ARCH}.tar.xz" && \
  tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1 --no-same-owner && \
  rm /tmp/node.tar.xz && \
  node --version && \
  echo "**** build notea ${VERSION} ****" && \
  mkdir -p /src /out/notea /out/licenses && \
  curl -fsSL -o /tmp/notea.tar.gz \
    "https://github.com/QingWei-Li/notea/archive/refs/tags/v${VERSION}.tar.gz" && \
  tar xzf /tmp/notea.tar.gz -C /src --strip-components=1 && \
  rm /tmp/notea.tar.gz && \
  cd /src && \
  yarn install --frozen-lockfile --ignore-engines && \
  yarn build && \
  cp -r public .next node_modules package.json scripts /out/notea/ && \
  (cp /src/next.config.* /out/notea/ 2>/dev/null || true) && \
  cp LICENSE /out/licenses/notea-LICENSE && \
  rm -rf /tmp/*

# Stage 2: build MinIO from its last source tag. Release binaries are no longer served (410 Gone).
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9 AS minio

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
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG NODE_VERSION
ARG TARGETARCH
USER root

# Node 18 for running notea (node 26 breaks its old Next.js build output).
RUN \
  echo "**** installing Node ${NODE_VERSION} for notea runtime ****" && \
  case "${TARGETARCH}" in \
    amd64) NODE_ARCH=x64 ;; \
    arm64) NODE_ARCH=arm64 ;; \
    *) echo "unsupported arch: ${TARGETARCH}" && exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/node.tar.xz "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${NODE_ARCH}.tar.xz" && \
  tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1 --no-same-owner && \
  rm /tmp/node.tar.xz && \
  node --version

ARG VERSION
ARG MINIO_VERSION
USER root

COPY --from=notea /out/notea /app/notea
COPY --from=notea /out/licenses/ /usr/share/licenses/notea/
COPY --from=minio /out/minio /usr/local/bin/minio
COPY --from=minio /out/licenses/ /usr/share/licenses/minio/

# Next writes its build cache under .next/cache, which must not live in the read-only /app.
RUN \
  rm -rf /app/notea/.next/cache && \
  ln -s /tmp/next-cache /app/notea/.next/cache && \
  chmod -R a+rX /app

ENV HOME=/tmp/home \
  NODE_ENV=production \
  NEXT_TELEMETRY_DISABLED=1 \
  NODE_OPTIONS=--openssl-legacy-provider \
  CONFIG_FILE=/config/notea.yml

USER apps
COPY --chmod=0755 . /

EXPOSE 3000 9000

VOLUME /config

WORKDIR /app/notea

CMD ["/start.sh"]
