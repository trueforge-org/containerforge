# UNVERIFIED: the Node major in python:3.15.2 must be 24 or newer (upstream uses node:24-alpine)
FROM ghcr.io/trueforge-org/python:3.15.2 AS build

ARG VERSION

ENV YARN_CACHE_FOLDER=/tmp/yarn \
    NPM_CONFIG_CACHE=/tmp/npm \
    DO_NOT_TRACK=1

USER root

# Fetch the release tarball and verify it against the published checksum.
# The upstream .sha256 file names the tarball as dashy-<version>.tar.gz, so sha256sum -c
# needs the download to keep that file name.
RUN set -eux; \
    mkdir -p /tmp/src; \
    curl -fsSL -o "/tmp/dashy-${VERSION}.tar.gz" "https://github.com/Lissy93/dashy/releases/download/${VERSION}/dashy-${VERSION}.tar.gz"; \
    curl -fsSL -o "/tmp/dashy-${VERSION}.tar.gz.sha256" "https://github.com/Lissy93/dashy/releases/download/${VERSION}/dashy-${VERSION}.tar.gz.sha256"; \
    (cd /tmp && sha256sum -c "dashy-${VERSION}.tar.gz.sha256"); \
    tar -xzf "/tmp/dashy-${VERSION}.tar.gz" -C /tmp/src --strip-components=1; \
    rm -f "/tmp/dashy-${VERSION}.tar.gz" "/tmp/dashy-${VERSION}.tar.gz.sha256"

# The tarball holds source (not a prebuilt dist/). yarn 1.22.22 (upstream packageManager) comes from the
# ubuntu base. corepack is not used: Node 25+ no longer bundles it, so `corepack enable` fails with exit 127.
# NODE_ENV=development makes yarn 1 install devDependencies (vite is one); a NODE_ENV=production
# inherited from the base image would skip them and fail `yarn build` with "vite: not found".
RUN set -eux; \
    cd /tmp/src; \
    NODE_ENV=development yarn install --frozen-lockfile --network-timeout 600000; \
    NODE_ENV=development yarn build

# Production dependencies only (as upstream's deps stage)
FROM build AS deps
RUN set -eux; \
    cd /tmp/src; \
    rm -rf node_modules; \
    yarn install --production --frozen-lockfile --network-timeout 600000; \
    yarn cache clean

FROM ghcr.io/trueforge-org/python:3.15.2

ARG VERSION

ENV NODE_ENV=production \
    IS_DOCKER=true \
    PORT=8080

USER root

COPY --from=deps /tmp/src/node_modules /app/dashy/node_modules
COPY --from=build /tmp/src/dist /app/dashy/dist
COPY --from=build /tmp/src/public /app/dashy/public
COPY --from=build /tmp/src/services /app/dashy/services
COPY --from=build /tmp/src/server.js /app/dashy/server.js
COPY --from=build /tmp/src/package.json /app/dashy/package.json
COPY --from=build /tmp/src/src/utils/config/ConfigSchema.json /app/dashy/src/utils/config/ConfigSchema.json

# Default config, seeded into /config by start.sh only when missing
COPY --from=build /tmp/src/user-data/conf.yml /defaults/conf.yml

# Config and icons are written to /config (app root is read-only at runtime)
RUN set -eux; \
    ln -s /config/user-data /app/dashy/user-data; \
    rm -rf /app/dashy/public/item-icons; \
    ln -s /config/item-icons /app/dashy/public/item-icons; \
    chown -R root:root /app/dashy /defaults; \
    chmod -R 0755 /app/dashy /defaults

# run as 568
USER apps
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME ["/config"]
WORKDIR /app/dashy
CMD ["/start.sh"]
