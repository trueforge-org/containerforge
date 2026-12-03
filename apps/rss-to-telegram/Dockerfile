
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS build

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
# UNVERIFIED: Node 26 builds this Node 16 (NestJS 8, Prisma 3) project; if it fails, record it in the PR.
WORKDIR /app
# carbon-now-cli (dev dependency, not used at runtime) postinstall runs `playwright install --with-deps`, which calls apt
# with package names that do not exist on this base. Skip all install scripts, rebuild only the prisma packages, then
# generate the prisma client (normally done by the skipped @prisma/client postinstall) so tsc finds its types.
RUN npm ci --ignore-scripts \
  && npm rebuild @prisma/engines @prisma/client prisma \
  && ./node_modules/.bin/prisma generate \
  && npm run build \
  && rm -rf /tmp/npm

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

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

ENV HOME=/config TZ=Etc/UTC

USER apps
COPY --chmod=0755 . /

WORKDIR /app

VOLUME /config
