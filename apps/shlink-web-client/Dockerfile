FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS fetch

ARG VERSION
# UNVERIFIED: no upstream checksum is published for the dist zip. Pin the SHA-256
# of the release asset in docker-bake.hcl. An empty value makes the check fail,
# so the build stops until it is set.
USER root

# UNVERIFIED: whether the base already ships unzip. Remove this install if it does.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends unzip; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    curl -fsSL -o /tmp/dist.zip "https://github.com/shlinkio/shlink-web-client/releases/download/v${VERSION}/shlink-web-client_${VERSION}_dist.zip"; \
    unzip -q /tmp/dist.zip -d /tmp/dist; \
    rm -f /tmp/dist.zip

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:224cc29e7c011a49522ae753b8b30206277a6059dcccc6a9fa3aa30a5bea9062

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
