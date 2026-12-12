FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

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
