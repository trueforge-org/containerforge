# Build stage: Elixir 1.20.5 / OTP 29 toolchain on Ubuntu 26.04 (glibc), matching the runtime base.
# Upstream builds on Alpine/musl; this image deliberately differs and uses the hexpm toolchain image.
FROM hexpm/elixir:1.20.5-erlang-29.1.3-ubuntu-resolute-20261123@sha256:6264fc4fa463f66cf261fc91389016449be98ce6569b36220ebe614bac566b0f AS build

ARG VERSION
USER root
WORKDIR /src

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        git \
        nodejs \
        npm \
        openssl; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    curl -fsSL "https://gitlab.com/shibaobun/cannery/-/archive/${VERSION}/cannery-${VERSION}.tar.gz" \
        | tar xz --strip-components=1 -C /src

# Caches go to /tmp. The build stage is discarded, so only the release is kept.
ENV MIX_ENV=prod \
    HEX_HOME=/tmp/hex \
    MIX_HOME=/tmp/mix \
    npm_config_cache=/tmp/npm

# UNVERIFIED: upstream fetches rebar3 from GitHub with a SHA-512 check. The hash is not in plan.md; add it when pinned.
# heroicons is a git dependency and is fetched from GitHub at build time.
RUN set -eux; \
    mix local.hex --force; \
    mix local.rebar --force; \
    mix deps.get --only prod; \
    npm --prefix ./assets ci --no-audit --loglevel=error; \
    # phoenix-colocated/cannery is not a real package (not on npm/Hex, not a dep); remove its broken import
    sed -i "/phoenix-colocated\/cannery/d" assets/js/app.js; \
    sed -i 's/, \.\.\.colocatedHooks//' assets/js/app.js; \
    mix assets.deploy; \
    mix release --overwrite; \
    mkdir -p /out/licenses; \
    cp -a _build/prod/rel/cannery /out/app; \
    cp -a priv /out/app/priv; \
    cp LICENSE.md /out/licenses/LICENSE.md; \
    rm -rf /tmp/hex /tmp/mix /tmp/npm

# Final stage
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

USER root

# UNVERIFIED package names on 26.04. Check with ldd on /app/bin/cannery and dpkg before keeping them.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        libncurses6 \
        libstdc++6 \
        openssl; \
    rm -rf /var/lib/apt/lists/* /tmp/*

COPY --from=build /out/app /app
COPY --from=build /out/licenses /usr/share/licenses/cannery

# Only /config is writable. The release, its priv/ and the helper scripts stay read-only.
ENV HOME=/config \
    RELEASE_TMP=/tmp \
    PORT=4000 \
    UPLOADS_PATH=/config/uploads

USER apps
COPY --chmod=0755 . /

EXPOSE 4000
VOLUME /config

CMD ["/start.sh"]
