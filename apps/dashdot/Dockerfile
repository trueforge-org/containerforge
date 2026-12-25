# Initial draft from plan.md. Not built or tested.
# UNVERIFIED: Node and Yarn versions in the python base (plan section 3). Check before relying on them.

############## build ##############
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS build

ARG VERSION
ARG TARGETARCH

USER root

RUN set -eux; \
    apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ca-certificates \
      curl; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    npm install -g --force corepack@0.34.7; \
    corepack enable

RUN set -eux; \
    mkdir -p /tmp/src; \
    curl -fL -o /tmp/dashdot.tar.gz "https://github.com/MauriceNino/dashdot/archive/refs/tags/v${VERSION}.tar.gz"; \
    tar xzf /tmp/dashdot.tar.gz -C /tmp/src --strip-components=1; \
    rm -f /tmp/dashdot.tar.gz

# Ookla speedtest CLI. Only used when DASHDOT_ACCEPT_OOKLA_EULA=true. arm/v7 is out of scope.
RUN set -eux; \
    case "${TARGETARCH}" in \
      amd64) ookla_arch=x86_64 ;; \
      arm64) ookla_arch=aarch64 ;; \
      *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fL -o /tmp/speedtest.tgz "https://install.speedtest.net/app/cli/ookla-speedtest-1.1.1-linux-${ookla_arch}.tgz"; \
    tar xzf /tmp/speedtest.tgz -C /usr/local/bin speedtest; \
    rm -f /tmp/speedtest.tgz

# Caches stay in /tmp. Nothing is written under /config (the app has no persistent state).
ENV NODE_ENV=production \
    COREPACK_HOME=/tmp/corepack \
    YARN_CACHE_FOLDER=/tmp/yarn-cache \
    npm_config_cache=/tmp/npm-cache

WORKDIR /tmp/src
RUN set -eux; \
    corepack enable; \
    yarn --immutable; \
    yarn build:prod

# Stage the runtime tree the way upstream's prod stage does, under /app/dashdot.
# Since v8 the bundles run with node directly and need no node_modules.
RUN set -eux; \
    mkdir -p /app/dashdot/server /app/dashdot/view /app/dashdot/cli; \
    cp -r /tmp/src/apps/server/dist /app/dashdot/server/; \
    cp -r /tmp/src/apps/view/dist /app/dashdot/view/; \
    cp -r /tmp/src/apps/cli/dist /app/dashdot/cli/; \
    printf '{"version":"%s","buildhash":"unknown"}\n' "${VERSION}" > /app/dashdot/version.json

############## runtime ##############
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

USER root

# Host detail tools from upstream's apk list. UNVERIFIED: apt package names on this base.
# Useful host data also needs privileges that the plan does not grant (plan section 9).
RUN set -eux; \
    apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      util-linux \
      mdadm \
      dmidecode \
      lm-sensors; \
    rm -rf /var/lib/apt/lists/*

COPY --from=build /app/dashdot /app/dashdot
COPY --from=build /usr/local/bin/speedtest /usr/local/bin/speedtest

ENV NODE_ENV=production \
    DASHDOT_RUNNING_IN_DOCKER=true \
    DASHDOT_PORT=3001 \
    HOME=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 3001

WORKDIR /app/dashdot
