# hadolint ignore=DL3007
# UNVERIFIED: build stage. The whole monorepo build (yarn 1 + turbo) has not been run.
FROM ghcr.io/trueforge-org/python:3.15.2 AS build

ARG VERSION
ARG XO_REF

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

# The source is pinned to a commit, because the version tags do not match the xo-server package version.
# A git checkout is used instead of a tarball, because the xo-server build runs `git rev-parse --short HEAD`.
RUN git init -q /app/xen-orchestra && \
    cd /app/xen-orchestra && \
    git fetch -q --depth 1 https://github.com/vatesfr/xen-orchestra.git "${XO_REF}" && \
    git checkout -q FETCH_HEAD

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

# Fails when XO_REF is not the commit for VERSION (see docker-bake.hcl).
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
FROM ghcr.io/trueforge-org/python:3.15.2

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

# No LICENSE file exists upstream. AGPL-3.0 text is copied from the system copy if present.
# UNVERIFIED: the plan suggests fetching the AGPL text from gnu.org with a checksum when the system copy is missing.
RUN mkdir -p /usr/share/licenses/xen-orchestra && \
    cp /app/xen-orchestra/README.md /usr/share/licenses/xen-orchestra/README.md && \
    if [ -f /usr/share/common-licenses/AGPL-3 ]; then cp /usr/share/common-licenses/AGPL-3 /usr/share/licenses/xen-orchestra/LICENSE; fi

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
