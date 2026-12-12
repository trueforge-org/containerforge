# Web build: React frontend. Upstream is dormant and uses a Node 12-era toolchain.
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS web

ARG VERSION
USER root
WORKDIR /src

ENV npm_config_cache=/tmp/npm \
    NODE_OPTIONS=--openssl-legacy-provider

# VERSION is the upstream git commit (no releases or tags exist).
RUN set -eux; \
    curl -fsSL "https://github.com/trango-io/trango-self-hosted/archive/${VERSION}.tar.gz" \
        | tar xz --strip-components=1 -C /src; \
    cd /src/app; \
    npm ci --legacy-peer-deps; \
    npm run build; \
    sed -i "s/host='0.0.0.0'/host='127.0.0.1'/" api.py; \
    mkdir -p /out/www /out/api; \
    cp -a /src/app/build/. /out/www/; \
    cp /src/app/api.py /out/api/api.py; \
    cp /src/LICENSE /out/LICENSE; \
    rm -rf /tmp/npm

# C++ discovery server (WebSocketWS). Built from the same upstream commit.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS ws

ARG VERSION
USER root
WORKDIR /src

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        g++ \
        libboost1.90-dev \
        libssl-dev; \
    curl -fsSL "https://github.com/trango-io/trango-self-hosted/archive/${VERSION}.tar.gz" \
        | tar xz --strip-components=1 -C /src; \
    sed -i 's/asio::executor get_socket_executor(/auto get_socket_executor(/' \
        /src/discoveryserver/lib/SimpleWebSocketServer/asio_compatibility.hpp; \
    grep -q '^  auto get_socket_executor(' /src/discoveryserver/lib/SimpleWebSocketServer/asio_compatibility.hpp; \
    cd /src/discoveryserver/src; \
    mkdir -p /out; \
    g++ main.cpp WebSocketMainWS.cpp WebSocketWS.cpp \
        -I ../lib/SimpleWebSocketServer/ \
        -lssl -lcrypto -lpthread \
        -o /out/WebSocketWS; \
    cp config.ini /out/config.ini; \
    rm -rf /var/lib/apt/lists/*

# Final stage
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION
USER root

# Boost.System is header-only since Boost 1.69, so no boost runtime package is needed on 26.04.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        libssl3t64 \
        nginx \
        openssl; \
    rm -rf /var/lib/apt/lists/* /tmp/*

# Flask API for /checkurl. UNVERIFIED: flask-restful compatibility with current Flask. Pin versions after testing.
RUN /app/venv/bin/pip install --no-cache-dir flask flask-restful flask-cors

COPY --from=web /out/www /app/www
COPY --from=web /out/api /app/api
COPY --from=web /out/LICENSE /usr/share/licenses/trango/LICENSE
COPY --from=ws /out/WebSocketWS /app/bin/WebSocketWS
COPY --from=ws /out/config.ini /app/bin/config.ini

# Only /config is writable. Nginx, the API and the discovery server run from /tmp/trango.
ENV HOME=/config

USER apps
COPY --chmod=0755 . /

EXPOSE 8080 8443
VOLUME /config
WORKDIR /config

CMD ["/start.sh"]
