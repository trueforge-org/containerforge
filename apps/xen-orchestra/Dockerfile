# hadolint ignore=DL3007
# UNVERIFIED: build stage. The whole monorepo build (yarn 1 + turbo) has not been run.
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS build

ARG VERSION

USER root
WORKDIR /app/xen-orchestra

# libfuse-dev provides the headers and libfuse.so that fuse-native links against on arm64 (see the build step).
# hadolint ignore=DL3008,DL3015
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        curl \
        libfuse-dev \
        libpng-dev \
        pkg-config \
        python3 \
    && rm -rf /var/lib/apt/lists/*

# Build caches go to /tmp.
ENV HOME=/tmp \
    YARN_CACHE_FOLDER=/tmp/yarn \
    npm_config_cache=/tmp/npm \
    TURBO_TELEMETRY_DISABLED=1

# vatesfr/xen-orchestra has no tags for xo-server releases, and the ronivay image tags (VERSION) are the
# xo-server package version. Check out the commit that sets packages/xo-server to VERSION.
# A git checkout is used instead of a tarball, because the xo-server build runs `git rev-parse --short HEAD`.
RUN git clone -q --filter=blob:none --no-checkout --single-branch --branch master \
      https://github.com/vatesfr/xen-orchestra.git /app/xen-orchestra && \
    cd /app/xen-orchestra && \
    ref="" && \
    for c in $(git log --format=%H -- packages/xo-server/package.json); do \
      v="$(git show "${c}:packages/xo-server/package.json" | node -p 'JSON.parse(require("fs").readFileSync(0, "utf8")).version')"; \
      if [ "${v}" = "${VERSION}" ]; then ref="${c}"; elif [ -n "${ref}" ]; then break; fi; \
    done && \
    if [ -z "${ref}" ]; then echo "No vatesfr/xen-orchestra commit sets xo-server to ${VERSION}" >&2; exit 1; fi && \
    git checkout -q "${ref}"

# UNVERIFIED: yarn 1.22.22 may already be in the base. Install it only if it is missing.
RUN command -v yarn >/dev/null 2>&1 || npm i -g yarn@1.22.22

# Build. The paths are the same as in the final image, because the plugin symlinks use absolute targets.
# fuse-shared-library-linux bundles an x86-64 libfuse.so, which fails to link on arm64 (fuse-native build).
# On arm64 the install runs without scripts, the bundled library is replaced by the distro libfuse
# (2.9.x, the same API as the bundled copy), and then the install scripts are run with npm rebuild.
RUN yarn config set network-timeout 200000 && \
    if [ "$(uname -m)" = "aarch64" ]; then \
      yarn install --frozen-lockfile --ignore-scripts && \
      FUSE_DIR=/app/xen-orchestra/node_modules/fuse-shared-library-linux/libfuse && \
      rm -rf "${FUSE_DIR}/lib" "${FUSE_DIR}/include" && \
      ln -s /usr/lib/aarch64-linux-gnu "${FUSE_DIR}/lib" && \
      ln -s /usr/include/fuse "${FUSE_DIR}/include" && \
      npm rebuild; \
    else \
      yarn install --frozen-lockfile; \
    fi && \
    yarn build && \
    rm -rf /tmp/* /app/xen-orchestra/.git

# Fails when the checked-out source is not xo-server VERSION.
RUN test "$(node -p "require('./packages/xo-server/package.json').version")" = "${VERSION}"

# Plugins are symlinked into xo-server/node_modules, as upstream does.
RUN cd /app/xen-orchestra/packages && \
    for d in */; do \
      p="${d%/}"; \
      case "$p" in \
        xo-server|xo-web|xo-server-cloud|xo-server-test|xo-server-test-plugin) continue ;; \
      esac; \
      ln -sfn "/app/xen-orchestra/packages/$p" "/app/xen-orchestra/packages/xo-server/node_modules/$p"; \
    done

# ---------------------------------------------------------------------------
# UNVERIFIED: valkey replaces the redis-server of the upstream image. Package availability on 26.04 is not checked.
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION
ARG VALKEY_PACKAGE_VERSION

USER root

# envsubst comes from gettext-base. UNVERIFIED: the plan says it is in the base. Add the package only if the base lacks it.
# hadolint ignore=DL3008,DL3015
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        "valkey-server=${VALKEY_PACKAGE_VERSION}" \
        "valkey-tools=${VALKEY_PACKAGE_VERSION}" \
        cifs-utils \
        libfuse2t64 \
        libvhdi-utils \
        libxml2-16 \
        lvm2 \
        netbase \
        nfs-common \
        ntfs-3g \
        procps \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

COPY --from=build /app/xen-orchestra /app/xen-orchestra

RUN mkdir -p /var/lib/xo-server && \
    chown apps:apps /var/lib/xo-server

ENV HOME=/config \
    HTTP_PORT=8080 \
    XO_REDIS_URI="" \
    TZ=Etc/UTC

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
WORKDIR /app/xen-orchestra/packages/xo-server

CMD ["/start.sh"]
