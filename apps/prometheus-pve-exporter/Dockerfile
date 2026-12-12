FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

ARG VERSION
USER root

# Install at build time only. /app/venv is read-only at runtime.
RUN echo "*** Installing prometheus-pve-exporter ***" && \
  /app/venv/bin/python -m pip install --no-cache-dir "prometheus-pve-exporter==${VERSION}" && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 9221

VOLUME /config
