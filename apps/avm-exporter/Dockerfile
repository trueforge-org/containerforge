
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION=4.0.3

ENV FRITZ_LISTEN_ADDRESS=0.0.0.0 \
    HOME=/config

USER root

# Pure Python wheel (no apt packages needed).
RUN /app/venv/bin/pip install --no-cache-dir "fritz-exporter==${VERSION}" \
    && chown -R root:root /app && chmod -R 755 /app \
    && rm -rf /root/.cache /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 9787
VOLUME /config
WORKDIR /config
