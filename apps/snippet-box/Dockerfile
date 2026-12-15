# hadolint ignore=DL3007
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION
ARG TARGETARCH

ENV NODE_ENV=production \
    PORT=5000 \
    HOME=/config

USER root

# Build tools for the native Node modules (sqlite3). Removed again at the end of this layer.
# node-sass 6 cannot build on the Node major in this base, so the client uses Dart Sass (`sass`) instead.
# hadolint ignore=DL3008,DL3015
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        python3 \
        python3-dev \
        python-is-python3 \
    && rm -rf /var/lib/apt/lists/*

# Fetch the source at the pinned commit, install, and build the server and the React client.
# The client is react-scripts 4 (webpack 4), which needs the legacy OpenSSL provider on the Node in this base.
# NODE_ENV=production (set above) makes npm skip devDependencies, but the build needs them
# (npm-run-all, typescript) and the client needs its own dependencies, so install them explicitly.
# UNVERIFIED: the source archive has no published checksum. The commit SHA in VERSION is the pin.
RUN mkdir -p /app/snippet-box \
    && curl -fsSL -o /tmp/snippet-box.tar.gz "https://github.com/pawelmalak/snippet-box/archive/${VERSION}.tar.gz" \
    && tar -xzf /tmp/snippet-box.tar.gz -C /app/snippet-box --strip-components=1 \
    && rm -f /tmp/snippet-box.tar.gz \
    && cd /app/snippet-box \
    && npm install --include=dev \
    && sed -i 's/"node-sass": "\^6\.0\.1"/"sass": "1.32.13"/' client/package.json \
    && grep -q '"sass": "1.32.13"' client/package.json \
    && npm install --prefix=client --include=dev \
    && NODE_OPTIONS=--openssl-legacy-provider npm run build \
    && mv /app/snippet-box/client/build /app/snippet-box/public \
    && npm prune --omit=dev \
    && rm -rf /app/snippet-box/client/node_modules

# SQLite writes data/db.sqlite3 relative to the working directory. Point data/ at the persistent volume.
RUN ln -s /config/data /app/snippet-box/data \
    && chown -R apps:apps /app/snippet-box \
    && chmod -R 755 /app/snippet-box \
    && npm cache clean --force \
    && apt-get purge -y --auto-remove build-essential python3-dev \
    && rm -rf /tmp/* /root/.npm /root/.cache /var/lib/apt/lists/*

COPY --chmod=0755 start.sh /start.sh

USER apps
COPY --chmod=0755 . /
WORKDIR /app/snippet-box

EXPOSE 5000
VOLUME /config

CMD ["/start.sh"]
