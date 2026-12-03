FROM ghcr.io/trueforge-org/python:3.15.2

ARG VERSION

ENV HOME=/config \
    NODE_ENV=production \
    NPM_CONFIG_CACHE=/tmp/npm-cache \
    NPM_CONFIG_UPDATE_NOTIFIER=false

USER root

# build-essential is only needed if sqlite3 has no prebuilt binary for this arch. Purged after npm ci.
# sqlite3@5 bundles node-gyp 8.x, whose gyp imports distutils (removed in Python 3.12+).
# setuptools provides the distutils shim for the base Python that node-gyp runs; removed again after npm ci.
# UNVERIFIED: the Node major in the base works with sqlite3@5 (upstream uses Node 23).
# jsonwebtoken 9.0.2 -> jws 3 -> buffer-equal-constant-time reads SlowBuffer, which the bundled Node no longer has.
# jsonwebtoken 9.0.3 uses jws 4, which does not, so it is installed over the lock's 9.0.2.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends build-essential; \
    rm -rf /var/lib/apt/lists/*; \
    mkdir -p /app/wdosg /usr/share/licenses/wdosg; \
    curl -fsSL "https://github.com/SoulRaven80/wdosg/archive/refs/tags/v${VERSION#v}.tar.gz" \
        -o /tmp/wdosg.tar.gz; \
    tar xzf /tmp/wdosg.tar.gz -C /app/wdosg --strip-components=1; \
    rm -f /tmp/wdosg.tar.gz; \
    cd /app/wdosg; \
    python3 -m pip install --no-cache-dir "setuptools<81"; \
    npm ci --omit=dev --no-audit --no-fund; \
    npm install --omit=dev --no-audit --no-fund jsonwebtoken@9.0.3; \
    python3 -m pip uninstall -y setuptools; \
    cp LICENSE /usr/share/licenses/wdosg/LICENSE; \
    chown -R root:root /app; \
    chmod -R u=rwX,go=rX /app; \
    npm cache clean --force; \
    apt-get purge -y --auto-remove build-essential; \
    apt-get clean; \
    rm -rf /tmp/* /var/lib/apt/lists/*

USER apps
COPY --chmod=0755 . /

WORKDIR /config
EXPOSE 3001
VOLUME /config
