FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION

ENV \
    HOME=/config \
    XDG_CACHE_HOME=/tmp/.cache \
    PIP_NO_CACHE_DIR=1

USER root
WORKDIR /app

# wheels for 3.15 are not confirmed. Fallback base: ghcr.io/trueforge-org/python:3.14.8
RUN set -eux; \
    /app/venv/bin/pip install --no-cache-dir "glances[web]==${VERSION}"; \
    mkdir -p /usr/share/licenses/glances; \
    curl -fsSL -o /usr/share/licenses/glances/COPYING \
      "https://raw.githubusercontent.com/nicolargo/glances/v${VERSION}/COPYING"; \
    chown -R root:root /app; \
    chmod -R 755 /app; \
    rm -rf /root/.cache /tmp/*

USER apps
COPY --chmod=0755 . /
WORKDIR /config

EXPOSE 61208

VOLUME /config
