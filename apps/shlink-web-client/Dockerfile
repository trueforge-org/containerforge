FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS fetch

ARG VERSION
# UNVERIFIED: no upstream checksum is published for the dist zip. Pin the SHA-256
# of the release asset in docker-bake.hcl. An empty value makes the check fail,
# so the build stops until it is set.
ARG SHA256
USER root

# UNVERIFIED: whether the base already ships unzip. Remove this install if it does.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends unzip; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    curl -fsSL -o /tmp/dist.zip "https://github.com/shlinkio/shlink-web-client/releases/download/v${VERSION}/shlink-web-client_${VERSION}_dist.zip"; \
    echo "${SHA256}  /tmp/dist.zip" | sha256sum -c -; \
    unzip -q /tmp/dist.zip -d /tmp/dist; \
    rm -f /tmp/dist.zip

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:3a862278083a33d9ff969e987ee3a6ab24d2b928c35df07b2e69fa6f5d4e6cc1

ARG VERSION
ENV TZ=Etc/UTC

# Static SPA files, read-only at runtime. The zip extracts into a top-level
# shlink-web-client_${VERSION}_dist/ directory, so that directory is copied.
# The base image's CMD serves them with /config/nginx.conf, and the site from
# defaults/default.conf is seeded by docker-entrypoint.d/10-shlink.sh.
COPY --from=fetch --chown=568:568 /tmp/dist/shlink-web-client_${VERSION}_dist /app/www

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config
