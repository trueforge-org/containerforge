
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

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
