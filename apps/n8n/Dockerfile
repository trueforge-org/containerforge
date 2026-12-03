# NOTE: initial draft, not built. Open decisions (plan section 10): the version (2.49.6 in the
# plan, 2.49.8 seen as latest on 2026-11-27) and the Sustainable Use License for distribution.
# The base Node major must be >= 24 (n8n engines), which is UNVERIFIED for python.

FROM ghcr.io/trueforge-org/python:3.15.2 AS build

# set version label
ARG VERSION
USER root

ENV npm_config_cache=/tmp/npm-cache \
    HOME=/tmp/home

# Install the published npm package into a prefix under /app. Build-time writes to /app are fine.
# Native modules (isolated-vm, sqlite3, kafka) compile here for this architecture.
# kafka-javascript builds its bundled librdkafka statically, which fails under the nested npm prefix
# (ar: ".../node_modules/: file format not recognized"). BUILD_LIBRDKAFKA=0 links the system librdkafka instead.
RUN \
  echo "**** install librdkafka ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends librdkafka-dev && \
  rm -rf /var/lib/apt/lists/* && \
  echo "**** install n8n ****" && \
  mkdir -p /app/n8n /tmp/home && \
  BUILD_LIBRDKAFKA=0 npm install -g --prefix /app/n8n "n8n@${VERSION}" && \
  echo "**** cleanup ****" && \
  npm cache clean --force && \
  rm -rf \
    /tmp/* \
    /root/.npm

FROM ghcr.io/trueforge-org/python:3.15.2

# set version label
ARG VERSION
USER root

COPY --from=build /app/n8n /app/n8n
# UNVERIFIED: LICENSE.md is at the root of the npm package. Confirm the path in the build.
COPY --from=build /app/n8n/lib/node_modules/n8n/LICENSE.md /usr/share/licenses/n8n/LICENSE.md

# The kafka native module links the system librdkafka shared library at runtime.
RUN \
  apt-get update && \
  apt-get install -y --no-install-recommends librdkafka1 && \
  rm -rf /var/lib/apt/lists/*

ENV NODE_ENV=production \
    SHELL=/bin/sh \
    # UNVERIFIED: upstream sets this per build (dev for snapshots). 'stable' is for release builds.
    N8N_RELEASE_TYPE=stable \
    # Chart-verified: the TrueCharts chart sets N8N_USER_FOLDER=/data, so the data folder moves to /config.
    N8N_USER_FOLDER=/config \
    XDG_CACHE_HOME=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 5678

VOLUME /config
WORKDIR /config
