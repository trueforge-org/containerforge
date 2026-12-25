
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS build

ARG VERSION
USER root

ENV \
  NPM_CONFIG_CACHE=/tmp/npm \
  SHARP_FORCE_GLOBAL_LIBVIPS=1 \
  npm_config_build_from_source=true

RUN apt-get update && apt-get install -y --no-install-recommends \
      unzip \
      build-essential \
      python3 \
      libvips-dev \
      libheif-dev \
      libraw-dev \
  && rm -rf /var/lib/apt/lists/*

RUN curl -fL -o /tmp/pigallery2-release.zip \
      "https://github.com/bpatrik/pigallery2/releases/download/${VERSION}/pigallery2-release.zip" \
  && unzip -q /tmp/pigallery2-release.zip -d /tmp/src \
  && rm /tmp/pigallery2-release.zip

# Rebuild native modules (sharp, sqlite) for this architecture instead of trusting the zip's node_modules.
WORKDIR /tmp/src
RUN npm ci --omit=dev \
  && rm -rf /tmp/npm

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
      libvips42 \
      ffmpeg \
  && rm -rf /var/lib/apt/lists/*

COPY --from=build /tmp/src /app/pigallery2
RUN mkdir -p /usr/share/licenses/pigallery2 \
  && cp /app/pigallery2/LICENSE /usr/share/licenses/pigallery2/LICENSE \
  && chown -R root:root /app && chmod -R 755 /app

# Upstream data paths remapped to /config (persistent) and /tmp (ephemeral).
# The default-* names are the ones the upstream image sets in its ENV.
ENV \
  NODE_ENV=production \
  PI_DOCKER=true \
  HOME=/config \
  default-Database-dbFolder=/config/db \
  default-Media-folder=/config/images \
  default-Media-tempFolder=/tmp \
  default-Extensions-folder=/config/config/extensions

USER apps
COPY --chmod=0755 . /

WORKDIR /app/pigallery2
# Upstream listens on 80. Non-root cannot bind it, so the port is set in defaults/config.json (UNVERIFIED key).
EXPOSE 8080

VOLUME /config
