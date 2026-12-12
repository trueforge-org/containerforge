
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS build

ARG VERSION
USER root

ENV npm_config_cache=/tmp/npm

# Source tarball only (no release assets, no published checksum)
RUN mkdir -p /app \
  && curl -fsSL -o /tmp/rss.tar.gz \
    "https://github.com/BoKKeR/RSS-to-Telegram-Bot/archive/refs/tags/${VERSION}.tar.gz" \
  && tar xzf /tmp/rss.tar.gz -C /app --strip-components=1 \
  && rm /tmp/rss.tar.gz

# Keep devDependencies: the prisma CLI is run by start_bot.sh at runtime.
WORKDIR /app
# carbon-now-cli (dev dependency, not used at runtime) postinstall runs `playwright install --with-deps`, which calls apt
# with package names that do not exist on this base. Skip all install scripts, rebuild only the prisma packages, then
# generate the prisma client (normally done by the skipped @prisma/client postinstall) so tsc finds its types.
#
# Prisma 3 does not know OpenSSL 3.5 (Ubuntu 26.04): "native" resolves to debian-openssl-3.5.x and generate fails with
# "Unknown binaryTarget". Pin the supported openssl-3.0.x engines (they run on the libssl3 of this base), download only
# those, and hand them to prisma as custom engine files through the PRISMA_*_BINARY variables (set only after the download, as they disable it).
RUN case "$(dpkg --print-architecture)" in \
      arm64) PT=linux-arm64-openssl-3.0.x ;; \
      *) PT=debian-openssl-3.0.x ;; \
    esac \
  && sed -i "s/binaryTargets = .*/binaryTargets = [\"${PT}\"]/" prisma/schema.prisma \
  && grep -q "${PT}" prisma/schema.prisma \
  && npm ci --ignore-scripts \
  && PRISMA_CLI_BINARY_TARGETS="${PT}" npm rebuild @prisma/engines @prisma/client prisma \
  && mkdir -p /app/prisma-engines \
  && E=/app/node_modules/@prisma/engines \
  && ln -s "${E}/libquery_engine-${PT}.so.node" /app/prisma-engines/query-engine.so.node \
  && ln -s "${E}/migration-engine-${PT}" /app/prisma-engines/migration-engine \
  && ln -s "${E}/introspection-engine-${PT}" /app/prisma-engines/introspection-engine \
  && ln -s "${E}/prisma-fmt-${PT}" /app/prisma-engines/prisma-fmt \
  && PRISMA_QUERY_ENGINE_LIBRARY=/app/prisma-engines/query-engine.so.node \
     PRISMA_MIGRATION_ENGINE_BINARY=/app/prisma-engines/migration-engine \
     PRISMA_INTROSPECTION_ENGINE_BINARY=/app/prisma-engines/introspection-engine \
     PRISMA_FMT_BINARY=/app/prisma-engines/prisma-fmt \
     ./node_modules/.bin/prisma generate \
  && npm run build \
  && rm -rf /tmp/npm

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
USER root

# start_bot.sh uses the sqlite3 CLI for the legacy database migration
RUN apt-get update && apt-get install -y --no-install-recommends \
      sqlite3 \
  && rm -rf /var/lib/apt/lists/*

COPY --from=build /app /app

# start_bot.sh writes config/... relative to /app. Point that at /config, which is the only writable path at runtime.
RUN ln -sfn /config /app/config \
  && chown -R root:root /app && chmod -R 755 /app

ENV HOME=/config TZ=Etc/UTC \
    PRISMA_QUERY_ENGINE_LIBRARY=/app/prisma-engines/query-engine.so.node \
    PRISMA_MIGRATION_ENGINE_BINARY=/app/prisma-engines/migration-engine \
    PRISMA_INTROSPECTION_ENGINE_BINARY=/app/prisma-engines/introspection-engine \
    PRISMA_FMT_BINARY=/app/prisma-engines/prisma-fmt

USER apps
COPY --chmod=0755 . /

WORKDIR /app

VOLUME /config
