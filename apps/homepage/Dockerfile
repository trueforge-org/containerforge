
# Build stage: Next.js standalone build from the tagged source.
# Both stages use the ubuntu base, which ships Node.js (the python base has no node or corepack).
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS builder

# set version label
ARG VERSION
USER root

# do not set CI=true: upstream skips install and build when CI is true
# pnpm rejects packages published less than 24h ago, which fails builds of fresh upstream releases.
# The frozen lockfile still pins every version and hash.
ENV NEXT_TELEMETRY_DISABLED=1 \
    PNPM_CONFIG_MINIMUM_RELEASE_AGE=0

RUN \
  echo "**** fetch source ****" && \
  mkdir -p /src/config && \
  curl -fL -o /tmp/homepage.tar.gz \
    "https://github.com/gethomepage/homepage/archive/refs/tags/${VERSION}.tar.gz" && \
  tar xzf /tmp/homepage.tar.gz -C /src --strip-components=1 && \
  rm -f /tmp/homepage.tar.gz && \
  echo "**** install and build ****" && \
  cd /src && \
  npm install -g --force corepack@latest && \
  corepack enable && \
  corepack prepare pnpm@latest --activate && \
  pnpm install --frozen-lockfile && \
  pnpm run build && \
  rm -rf /tmp/* $HOME/.cache

# final stage
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

USER root

# runtime tree from the standalone output (UNVERIFIED: LICENSE exists at the tag root)
COPY --from=builder /src/.next/standalone /app
COPY --from=builder /src/.next/static /app/.next/static
COPY --from=builder /src/public /app/public
COPY --from=builder /src/LICENSE /usr/share/licenses/homepage/LICENSE

# /app must stay read-only at runtime, so link the writable paths at build time.
# /app/config -> /config matches upstream's runtime symlink. /app/.next/cache -> /tmp (UNVERIFIED that Next writes here at runtime).
RUN \
  echo "**** link writable paths ****" && \
  ln -s /config /app/config && \
  ln -s /tmp/next-cache /app/.next/cache

ENV NODE_ENV=production \
    HOSTNAME=0.0.0.0 \
    PORT=3000 \
    HOME=/config

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 3000
VOLUME /config

WORKDIR /app
