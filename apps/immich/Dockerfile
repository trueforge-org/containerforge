
# Draft from plan.md section 4 (route: build from source). UNVERIFIED items are marked inline.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9 AS build

ARG VERSION
ARG TARGETARCH
# renovate: datasource=github-releases depName=libvips/libvips versioning=semver
ARG LIBVIPS_VERSION=8.19.0
USER root

ENV \
  PNPM_HOME=/tmp/pnpm-store \
  SHARP_FORCE_GLOBAL_LIBVIPS=true \
  RUSTUP_HOME=/tmp/rustup \
  CARGO_HOME=/tmp/cargo \
  PATH=/tmp/cargo/bin:${PATH}

# UNVERIFIED: Node major version must match v3.4.2 `engines` / `.nvmrc`; pin it once read from the source.
RUN echo "*** Installing build dependencies ***" && \
  apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    git \
    libvips-dev \
    nodejs \
    meson \
    ninja-build \
    npm \
    pkg-config \
    unzip \
    xz-utils && \
  rm -rf /var/lib/apt/lists/*

# @immich/native-core links libvips 8.19, newer than the 8.18 in the Ubuntu archive. Build it like upstream's base image.
RUN echo "*** Building libvips ***" && \
  curl -fL -o /tmp/vips.tar.xz \
    "https://github.com/libvips/libvips/releases/download/v${LIBVIPS_VERSION}/vips-${LIBVIPS_VERSION}.tar.xz" && \
  mkdir -p /tmp/vips && \
  tar xJf /tmp/vips.tar.xz -C /tmp/vips --strip-components=1 && \
  cd /tmp/vips && \
  meson setup build --prefix=/usr/local --buildtype=release --libdir=lib -Dintrospection=disabled && \
  ninja -C build install && \
  ldconfig && \
  mkdir -p /output/usr/local/lib && \
  cp -a /usr/local/lib/libvips*.so* /usr/local/lib/vips-modules-* /output/usr/local/lib/ && \
  cd / && rm -rf /tmp/vips /tmp/vips.tar.xz

# @immich/native-core is a Rust napi-rs addon that the server imports.
RUN echo "*** Installing Rust toolchain ***" && \
  curl -fsSL https://sh.rustup.rs | sh -s -- -y --no-modify-path --profile minimal --default-toolchain stable

# No checksum file is published upstream; the source is pinned by tag.
RUN echo "*** Downloading Immich source ***" && \
  curl -fL -o /tmp/immich.tar.gz \
    "https://github.com/immich-app/immich/archive/refs/tags/v${VERSION}.tar.gz" && \
  mkdir -p /tmp/immich && \
  tar xzf /tmp/immich.tar.gz -C /tmp/immich --strip-components=1 && \
  rm /tmp/immich.tar.gz

# Reverse geocoding data, fetched like upstream's base-server image does. The server refuses to start without it.
RUN echo "*** Downloading geodata ***" && \
  mkdir -p /output/app/immich/build/geodata && \
  cd /output/app/immich/build/geodata && \
  curl -fsSLO https://download.geonames.org/export/dump/cities500.zip && \
  curl -fsSLO https://download.geonames.org/export/dump/admin1CodesASCII.txt && \
  curl -fsSLO https://download.geonames.org/export/dump/admin2Codes.txt && \
  curl -fsSLO https://download.geonames.org/export/dump/countryInfo.txt && \
  curl -fsSLO https://raw.githubusercontent.com/nvkelso/natural-earth-vector/v5.1.2/geojson/ne_10m_admin_0_countries.geojson && \
  unzip -q cities500.zip && \
  rm cities500.zip && \
  date --iso-8601=seconds | tr -d "\n" > geodata-date.txt

WORKDIR /tmp/immich

# Build order follows upstream server/Dockerfile: sdk, plugin-sdk, native-core, server, web, cli.
RUN echo "*** Building Immich ***" && \
  npm install -g pnpm@12.26.0 && \
  pnpm install --frozen-lockfile && \
  pnpm --filter @immich/sdk build && \
  pnpm --filter @immich/plugin-sdk build && \
  pnpm --filter @immich/native-core build && \
  pnpm --filter immich build && \
  pnpm --filter immich --prod deploy /output/app/immich/server && \
  pnpm --filter immich-web build && \
  cp -a /tmp/immich/web/build /output/app/immich/web && \
  pnpm --filter @immich/cli build && \
  pnpm --filter @immich/cli --prod deploy /output/app/immich/cli && \
  install -D -m 0644 /tmp/immich/LICENSE /output/usr/share/licenses/immich/LICENSE

# UNVERIFIED: upstream symlinks the cli as server/bin/immich, and PATH below expects it there.
# UNVERIFIED: restic and restic-proxy (upstream copies them into the server image) are not added here until the server is confirmed to need them.

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  NODE_ENV=production \
  HOME=/config \
  IMMICH_BUILD_DATA=/app/immich/build \
  IMMICH_MEDIA_LOCATION=/config/data \
  PATH=/app/immich/server/bin:${PATH}

# UNVERIFIED: the Node runtime version must match the build stage.
RUN echo "*** Installing runtime dependencies ***" && \
  apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    libvips42 \
    nodejs \
    tini && \
  rm -rf /var/lib/apt/lists/*

COPY --from=build /output/ /

RUN echo "*** Setting up paths ***" && \
  ldconfig && \
  ln -s ../web /app/immich/build/www && \
  chown -R apps:apps /app/immich && chmod -R 755 /app/immich

USER apps
COPY --chmod=0755 . /

EXPOSE 2283

VOLUME /config
WORKDIR /app/immich/server
