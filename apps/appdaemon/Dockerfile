# stay on python 3.14 until appdaemon supports 3.15 (upstream requires-python <3.15)
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION

ENV HOME=/config

USER root

# appdaemon is a pure Python wheel, installed into the base venv at build time only.
RUN set -eux; \
    /app/venv/bin/pip install --no-cache-dir "appdaemon==${VERSION}"; \
    chown -R root:root /app; \
    chmod -R 755 /app; \
    rm -rf /root/.cache /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 5050
VOLUME /config
WORKDIR /config
