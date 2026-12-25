FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS build

ARG VERSION
USER root

# pnpm is pinned to the version the upstream builder uses; it is not renovate-managed.
# Built from the tag archive, since the release has no assets. UNVERIFIED: the tag archive URL until the first curl.
ENV npm_config_cache=/tmp/npm-cache

RUN apt-get update && \
    apt-get install -y --no-install-recommends git && \
    npm install -g pnpm@8.3.1 && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /tmp/ql && \
    curl -fL "https://github.com/whyour/qinglong/archive/refs/tags/v${VERSION}.tar.gz" | \
        tar xz -C /tmp/ql --strip-components=1 && \
    cd /tmp/ql && \
    pnpm install --prod --frozen-lockfile --store-dir /tmp/pnpm-store && \
    rm -rf /tmp/pnpm-store /tmp/npm-cache

# The tag archive has no built panel. The npm package of the same version ships it in static/.
RUN mkdir -p /tmp/ql-npm && \
    curl -fL "https://registry.npmjs.org/@whyour/qinglong/-/qinglong-${VERSION}.tgz" | \
        tar xz -C /tmp/ql-npm --strip-components=1 && \
    test -f /tmp/ql-npm/static/build/app.js && \
    rm -rf /tmp/ql/static && \
    mv /tmp/ql-npm/static /tmp/ql/static && \
    rm -rf /tmp/ql-npm

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
USER root

# Same packages as the upstream apk list. apt skips anything the base already provides.
# hadolint ignore=DL3008
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        git curl wget jq openssh-client procps netcat-openbsd unzip && \
    rm -rf /var/lib/apt/lists/*

COPY --from=build /tmp/ql /app/qinglong
COPY --from=build /tmp/ql/LICENSE /usr/share/licenses/qinglong/LICENSE

# Upstream hardcodes /ql/data. /app is read-only at runtime, so the data path is linked to /config/data now.
# Qinglong and OpenSSH use the passwd home (/home/apps) for ~/.ssh, so it is linked to /config/.ssh.
RUN mkdir -p /config && \
    chown -R apps:apps /app /config && \
    chmod -R 755 /app && \
    rm -rf /app/qinglong/data && \
    ln -s /config/data /app/qinglong/data && \
    mkdir -p /home/apps && \
    ln -s /config/.ssh /home/apps/.ssh

ENV QL_DIR=/app/qinglong \
    QL_CONTAINER=true \
    HOME=/config \
    LANG=C.UTF-8 \
    PIP_CACHE_DIR=/tmp/pip \
    NPM_CONFIG_PREFIX=/tmp/npm-global \
    npm_config_cache=/tmp/npm-cache

WORKDIR /app/qinglong

USER apps
COPY --chmod=0755 . /

EXPOSE 5700

VOLUME /config
