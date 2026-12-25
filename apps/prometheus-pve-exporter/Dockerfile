FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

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
