# Upstream: dani-garcia/vaultwarden docker/Dockerfile.debian @ 6ed6921 (Rust build, xx cross helper, web-vault).
# Adapted: Ubuntu final stage, USER apps, port 8080, data in /config.

FROM --platform=$BUILDPLATFORM docker.io/tonistiigi/xx@sha256:40fe21f44bb8cddf1eb1226db190d0a984118f62ee02a91b77d99448d28264a6 AS xx

# Each Vaultwarden release names the web-vault it belongs to, so the two always match without a second version to update.
FROM --platform=$BUILDPLATFORM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS vault
ARG VERSION
USER root
RUN set -eu; \
  apt-get update; \
  apt-get install -y --no-install-recommends ca-certificates curl; \
  rm -rf /var/lib/apt/lists/*; \
  mkdir /tmp/vault; \
  cd /tmp/vault; \
  curl -fsSL -o settings.yaml "https://raw.githubusercontent.com/dani-garcia/vaultwarden/${VERSION}/docker/DockerSettings.yaml"; \
  VAULT_VERSION="$(sed -n 's/^vault_version: "\(v[0-9.]*\)"$/\1/p' settings.yaml)"; \
  test -n "${VAULT_VERSION}"; \
  echo "web-vault ${VAULT_VERSION} for Vaultwarden ${VERSION}"; \
  file="bw_web_${VAULT_VERSION}.tar.gz"; \
  url="https://github.com/dani-garcia/bw_web_builds/releases/download/${VAULT_VERSION}"; \
  curl -fsSL -O "${url}/${file}" -O "${url}/sha256sums.txt"; \
  grep -F "${file}" sha256sums.txt | grep -v '\.asc' > file.sha256; \
  sha256sum -c file.sha256; \
  tar xzf "${file}" -C / --no-same-owner; \
  test -s /web-vault/index.html

FROM --platform=$BUILDPLATFORM docker.io/library/rust:1.100.1-slim-trixie@sha256:ad7ede69a91f2774ba938f9beeb7971568f056854f269b7be7b27cfb4d72062e AS build

ARG VERSION
ARG TARGETPLATFORM
ARG CARGO_PROFILE=release
ARG DB=sqlite,mysql,postgresql
ARG VW_VERSION=${VERSION}

ENV DEBIAN_FRONTEND=noninteractive \
  CARGO_HOME=/tmp/cargo

COPY --from=xx / /

RUN apt-get update && \
  apt-get install -y --no-install-recommends clang curl && \
  xx-apt-get install -y --no-install-recommends \
    libpq-dev \
    libpq5 \
    libssl-dev \
    libmariadb-dev \
    pkg-config \
    zlib1g-dev \
    xx-c-essentials && \
  rm -rf /var/lib/apt/lists/*

# Source is pinned by git tag (no release assets or checksum published upstream).
RUN mkdir -p /app && \
  curl -fsSL -o /tmp/vaultwarden.tar.gz \
    "https://github.com/dani-garcia/vaultwarden/archive/refs/tags/${VERSION}.tar.gz" && \
  tar xf /tmp/vaultwarden.tar.gz -C /app --strip-components=1 && \
  rm /tmp/vaultwarden.tar.gz

WORKDIR /app

# UNVERIFIED: the target-triple output path. The upstream Dockerfile copies the binary
# to /app/target/final/vaultwarden; confirm the cp source on the first build.
RUN if [ "$(xx-info arch)" = "arm64" ]; then \
    export RUSTFLAGS="-Clink-arg=-Wl,--fix-cortex-a53-843419"; \
  fi && \
  xx-cargo build --features "${DB}" --profile "${CARGO_PROFILE}" && \
  mkdir -p /app/target/final && \
  cp "/app/target/$(xx-cargo --print-target-triple)/${CARGO_PROFILE}/vaultwarden" /app/target/final/vaultwarden

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
USER root

# UNVERIFIED: DATA_FOLDER name for vaultwarden 1.37.5 (upstream image does not set it).
ENV ROCKET_PROFILE=release \
  ROCKET_ADDRESS=0.0.0.0 \
  ROCKET_PORT=8080 \
  DATA_FOLDER=/config/data \
  HOME=/config

# Check the base first: ca-certificates and openssl may already be present.
RUN echo "*** Installing runtime libraries ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ca-certificates \
    libmariadb3 \
    libpq5 \
    openssl && \
  rm -rf /var/lib/apt/lists/*

# web-vault is resolved relative to the working directory, so start.sh runs from /app.
COPY --from=vault /web-vault /app/web-vault
COPY --from=build /app/target/final/vaultwarden /app/vaultwarden

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
