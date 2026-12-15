# Stage 1: build the web UI (upstream stage "webui-build")
# hadolint ignore=DL3007
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS webui

ARG VERSION

WORKDIR /src
# The build runs as the non-root base user, which cannot remove /root/.npm, so keep the npm cache in /tmp.
ENV npm_config_cache=/tmp/.npm
# UNVERIFIED: the source archive has no published checksum. Pin the tag's commit SHA at review.
RUN curl -fsSL -o /tmp/qbitrr.tar.gz "https://github.com/Feramance/qBitrr/archive/refs/tags/v${VERSION}.tar.gz" \
    && tar -xzf /tmp/qbitrr.tar.gz --strip-components=1 -C /src \
    && rm -f /tmp/qbitrr.tar.gz \
    && cd /src/webui \
    && npm ci \
    && npm run build \
    && rm -rf /tmp/.npm /tmp/*

# Stage 2: runtime
# hadolint ignore=DL3007
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION

ENV QBITRR_DOCKER_RUNNING=69420 \
    QBITRR_SOURCE_BUILD=0 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONOPTIMIZE=1

USER root
WORKDIR /src

# Build and install the package into the base venv (/app/venv) at build time. Runtime never writes to /app.
COPY --from=webui /src /src
RUN cd /src \
    && /app/venv/bin/pip install --no-cache-dir ".[fast]" \
    && cd / \
    && rm -rf /src /tmp/* /root/.cache

COPY --chmod=0755 start.sh /start.sh

USER apps
COPY --chmod=0755 . /
WORKDIR /config

EXPOSE 6969
VOLUME /config

CMD ["/start.sh"]
