# Build stage: upstream builds a static musl binary with Crystal on Alpine (see upstream docker/Dockerfile).
# UNVERIFIED: the Crystal image digest must be pinned before merge.
FROM 84codes/crystal:1.22.3-alpine@sha256:f327c27a1c98396f4405efe8c8636dd0c6cf46daa92c2d610126036cf795a872 AS build

ARG VERSION
# OpenSSL is built from source in upstream. Version and SHA-256 match upstream docker/Dockerfile and
# the checksum published at https://www.openssl.org/source/openssl-3.6.5.tar.gz.sha256.
ARG OPENSSL_VERSION=3.6.5
ARG OPENSSL_SHA256=a2157c2830efdec3788939b00c9b0638306d3f0bbb76dc4832ee503bb397df98

RUN apk add --no-cache curl git perl linux-headers sqlite-static yaml-static libxml2-static xz-static

RUN set -eux; \
    : "${OPENSSL_SHA256:?OPENSSL_SHA256 must be set from upstream docker/Dockerfile (UNVERIFIED)}"; \
    curl -fL -o /tmp/openssl.tar.gz "https://www.openssl.org/source/openssl-${OPENSSL_VERSION}.tar.gz"; \
    echo "${OPENSSL_SHA256}  /tmp/openssl.tar.gz" | sha256sum -c -; \
    tar xzf /tmp/openssl.tar.gz -C /tmp; \
    cd "/tmp/openssl-${OPENSSL_VERSION}"; \
    ./Configure --prefix=/usr/local --openssldir=/etc/ssl no-apps no-shared; \
    make -j"$(nproc)" build_libs; \
    make install_dev; \
    rm -rf /tmp/openssl*

# Source for the release tag. A shallow clone is used instead of the tag tarball because the
# Crystal source runs `git rev-list HEAD` at compile time (CURRENT_COMMIT), which needs a .git directory.
RUN set -eux; \
    git clone --depth 1 --branch "${VERSION}" https://github.com/iv-org/invidious.git /src

WORKDIR /src
RUN shards install --production

# UNVERIFIED: the exact build line against the pinned upstream Dockerfile (release flags, link flags).
RUN mkdir -p /out && \
    crystal build ./src/invidious.cr --static --release --link-flags "-lxml2 -llzma -no-pie" -o /out/invidious

# Final stage
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
USER root

# UNVERIFIED: package names on Ubuntu 26.04 (Alpine names in upstream: rsvg-convert, ttf-opensans, tzdata).
# tini is not installed: the base image already runs tini as PID 1.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        librsvg2-bin \
        fonts-open-sans && \
    rm -rf /var/lib/apt/lists/*

COPY --from=build --chmod=0755 /out/invidious /app/invidious/invidious
COPY --from=build /src/assets /app/invidious/assets
COPY --from=build /src/locales /app/invidious/locales
COPY --from=build /src/config/sql /app/invidious/config/sql
# Seed config. Upstream renames config.example.yml to config.yml. start.sh copies it into /config.
COPY --from=build /src/config/config.example.yml /defaults/config.yml
# Upstream refuses to start while hmac_key is the CHANGE_ME!! placeholder. Ship a labelled placeholder instead.
RUN set -eux; \
    sed -i 's/^hmac_key: "CHANGE_ME!!"/hmac_key: "placeholder-hmac-key-change-me"/' /defaults/config.yml; \
    grep -q '^hmac_key: "placeholder-hmac-key-change-me"' /defaults/config.yml
COPY --from=build /src/LICENSE /usr/share/licenses/invidious/LICENSE

ENV HOME=/config

USER apps
COPY --chmod=0755 . /

EXPOSE 3000

VOLUME /config
