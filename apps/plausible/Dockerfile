# Elixir/Erlang match upstream v3.2.2 .tool-versions (OTP 28 breaks the pinned x509 dependency)
FROM hexpm/elixir:1.19.4-erlang-27.3.4.6-ubuntu-resolute-20260421@sha256:fa11922c39d3631659a71971f2c2cd8c73be62c8c456d3b0917e659f3b71b533 AS build

ARG VERSION

ENV \
  MIX_ENV=ce \
  NODE_ENV=production \
  HEX_HOME=/tmp/hex \
  MIX_HOME=/tmp/mix \
  npm_config_cache=/tmp/npm

USER root

RUN apt-get update && \
  apt-get install -y --no-install-recommends git build-essential python3 ca-certificates curl brotli && \
  rm -rf /var/lib/apt/lists/*

# UNVERIFIED: Node 24 per upstream Dockerfile. Copying binaries from a bookworm image may not match this glibc;
# installing Node in this stage is the alternative.
COPY --from=node:26.15.0-bookworm-slim@sha256:4a5807762790d6e489c993634938788d597859e636be4c5219f4f3690119ba2f /usr/local/bin/node /usr/local/bin/
COPY --from=node:26.15.0-bookworm-slim@sha256:4a5807762790d6e489c993634938788d597859e636be4c5219f4f3690119ba2f /usr/local/lib/node_modules /usr/local/lib/node_modules
# COPY --from dereferences the npm/npx symlinks, which then cannot find ../lib, so recreate them
RUN ln -sf ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && \
  ln -sf ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

RUN mkdir -p /src && \
  curl -fsSL "https://github.com/plausible/analytics/archive/refs/tags/v${VERSION}.tar.gz" | \
  tar xz -C /src --strip-components=1

WORKDIR /src

# Build steps follow the upstream Dockerfile at tag v${VERSION}; re-read it when bumping the version
RUN mix deps.get --only ce && \
  (cd assets && npm install) && \
  npm install --prefix ./tracker && \
  npm run deploy --prefix ./tracker && \
  mix assets.deploy && \
  mix phx.digest priv/static && \
  # UNVERIFIED: this step needs network at build time and may need a license acknowledgement
  mix download_country_database && \
  mix sentry.package_source_code && \
  mix release plausible --path /out

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION

ENV \
  HOME=/config \
  LANG=C.UTF-8 \
  LISTEN_IP=0.0.0.0 \
  DEFAULT_DATA_DIR=/config/data \
  RELEASE_TMP=/tmp/release

USER root

# UNVERIFIED: package names on Ubuntu 26.04; check ldd on the release's erts binaries
RUN apt-get update && \
  apt-get install -y --no-install-recommends ca-certificates libncurses6 libssl3t64 libstdc++6 openssl && \
  rm -rf /var/lib/apt/lists/*

COPY --from=build /out /app

COPY --from=build /src/LICENSE.md /usr/share/licenses/plausible/LICENSE.md
RUN echo "*** Finalising ***" && \
  # UNVERIFIED: third-party notices shipped under /app/priv
  chown -R apps:apps /app && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

EXPOSE 8000

VOLUME /config
