FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS frontend

ARG VERSION
USER root

RUN echo "*** Building cowyo frontend ***" && \
  mkdir -p /tmp/src && \
  curl -fL \
    "https://github.com/schollz/cowyo/archive/refs/tags/v${VERSION}.tar.gz" | \
  tar xz -C /tmp/src --strip-components=1 && \
  cd /tmp/src/web && \
  npm_config_cache=/tmp/npm-cache npm ci && \
  npm_config_cache=/tmp/npm-cache npm run build && \
  rm -rf /tmp/npm-cache

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9 AS build

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  CGO_ENABLED=0 \
  GOOS=linux \
  GOARCH=${TARGETARCH} \
  GOCACHE=/tmp/go-cache \
  GOPATH=/tmp/go

RUN echo "*** Fetching cowyo ${VERSION} ***" && \
  mkdir -p /tmp/src /app/cowyo && \
  curl -fL \
    "https://github.com/schollz/cowyo/archive/refs/tags/v${VERSION}.tar.gz" | \
  tar xz -C /tmp/src --strip-components=1

COPY --from=frontend /tmp/src/internal/site/build /tmp/src/internal/site/build

RUN echo "*** Building cowyo ***" && \
  cd /tmp/src && \
  go build -trimpath -ldflags="-s -w" -o /app/cowyo/cowyo ./cmd/cowyo && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/*

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
USER root

COPY --from=build /app/cowyo/ /app/cowyo/

ENV \
  HOME=/config \
  SQLITE_PATH=/config/cowyo2.sqlite3

USER apps
COPY --chmod=0755 . /

EXPOSE 8001

VOLUME /config

WORKDIR /config
