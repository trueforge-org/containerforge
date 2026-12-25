
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION=4.1.0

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
