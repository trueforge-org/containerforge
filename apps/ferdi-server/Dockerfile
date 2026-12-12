# hadolint ignore=DL3007
# UNVERIFIED: the upstream Dockerfile builds on alpine (musl). This draft builds on glibc, so the native sqlite3 module is rebuilt here.
# The python base ships Node v26, but the tag pins engines.node exactly, and Adonis refuses to build on any other version.
# The exact Node from the tag's engines.node is therefore installed in both stages under /opt/node.
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS build

ARG VERSION
ARG SOURCE_SHA256
ARG TARGETARCH

USER root
WORKDIR /app

# hadolint ignore=DL3008,DL3015
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        curl \
        git \
        libsqlite3-dev \
    && rm -rf /var/lib/apt/lists/*

# Source tarball, verified against the sha256 computed from the tag (upstream publishes no checksum).
RUN curl -fsSL "https://github.com/ferdium/ferdium-server/archive/refs/tags/v${VERSION}.tar.gz" -o /tmp/ferdium-server.tar.gz && \
    echo "${SOURCE_SHA256}  /tmp/ferdium-server.tar.gz" | sha256sum -c - && \
    mkdir -p /app/ferdi-server && \
    tar xzf /tmp/ferdium-server.tar.gz --strip-components=1 -C /app/ferdi-server && \
    rm -f /tmp/ferdium-server.tar.gz

# Node version from the tag's package.json (engines.node), so it follows VERSION. Read with python3 before any node exists.
# The tarball is checked against the SHASUMS256.txt that nodejs.org publishes for that version.
RUN set -eux; \
    node_version="$(python3 -c 'import json; print(json.load(open("/app/ferdi-server/package.json"))["engines"]["node"])')"; \
    case "${node_version}" in ""|*[!0-9.]*) echo "unexpected engines.node: ${node_version}" >&2; exit 1 ;; esac; \
    case "${TARGETARCH}" in amd64) node_arch=x64 ;; arm64) node_arch=arm64 ;; *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; esac; \
    cd /tmp; \
    curl -fsSLO "https://nodejs.org/dist/v${node_version}/node-v${node_version}-linux-${node_arch}.tar.gz"; \
    curl -fsSLO "https://nodejs.org/dist/v${node_version}/SHASUMS256.txt"; \
    grep " node-v${node_version}-linux-${node_arch}.tar.gz\$" SHASUMS256.txt | sha256sum -c -; \
    mkdir -p /opt/node; \
    tar xzf "node-v${node_version}-linux-${node_arch}.tar.gz" -C /opt/node --strip-components=1 --no-same-owner; \
    rm -f /tmp/node-v*.tar.gz /tmp/SHASUMS256.txt
ENV PATH=/opt/node/bin:${PATH}

# Caches go to /tmp, never to /config or /app.
ENV HOME=/tmp \
    CI=true \
    npm_config_cache=/tmp/npm \
    PNPM_HOME=/tmp/pnpm \
    npm_config_store_dir=/tmp/pnpm-store

# The pnpm version comes from the tag's package.json (engines.pnpm), so it follows VERSION.
# UNVERIFIED: upstream builds sqlite with `--config.build-from-source=sqlite --config.sqlite=...`; add those flags only if the install fails.
RUN cd /app/ferdi-server && \
    npm i -gf "pnpm@$(node -p 'require("./package.json").engines.pnpm')" && \
    pnpm -v && \
    pnpm install --frozen-lockfile && \
    pnpm build && \
    pnpm prune --prod && \
    rm -rf /tmp/*

# Recipes are cloned at build time (the tag has no recipe pin, so the image is not reproducible).
# The entrypoint of upstream pulls main at every start. This draft does not do that.
RUN git clone --depth 1 --branch main https://github.com/ferdium/ferdium-recipes /app/recipes-seed && \
    cd /app/recipes-seed && \
    npm i -gf "pnpm@$(node -p 'require("./package.json").engines.pnpm')" && \
    pnpm i && \
    pnpm package && \
    rm -rf /app/recipes-seed/.git /app/recipes-seed/node_modules /tmp/* && \
    chown -R apps:apps /app/recipes-seed

# ---------------------------------------------------------------------------
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

USER root
WORKDIR /app

# hadolint ignore=DL3008,DL3015
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        libsqlite3-0 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /opt/node /opt/node
ENV PATH=/opt/node/bin:${PATH}

# UNVERIFIED: @adonisjs/cli is unpinned, as in upstream. The version is installed globally here.
RUN npm_config_cache=/tmp/npm npm i -g @adonisjs/cli && \
    rm -rf /tmp/*

COPY --from=build /app/ferdi-server /app/ferdi-server
COPY --from=build /app/recipes-seed /app/recipes-seed

# The server reads ./recipes from its working directory. Point it at the persistent copy in /config.
RUN rm -rf /app/ferdi-server/recipes && \
    ln -s /config/recipes /app/ferdi-server/recipes && \
    mkdir -p /usr/share/licenses/ferdi-server && \
    cp /app/ferdi-server/LICENSE /usr/share/licenses/ferdi-server/LICENSE && \
    cp /app/recipes-seed/LICENSE.md /usr/share/licenses/ferdi-server/recipes-LICENSE.md

ENV HOST=0.0.0.0 \
    PORT=3333 \
    DATA_DIR=/config/data \
    HOME=/tmp \
    npm_config_cache=/tmp/npm \
    PNPM_HOME=/tmp/pnpm \
    npm_config_store_dir=/tmp/pnpm-store

USER apps
COPY --chmod=0755 . /

EXPOSE 3333

VOLUME /config
WORKDIR /app/ferdi-server

CMD ["/start.sh"]
