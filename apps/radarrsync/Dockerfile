FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

# VERSION is the upstream commit SHA (the fork has no tags). SHA256 is the archive digest.
ARG VERSION
USER root

ENV \
  PYTHONUNBUFFERED=1 \
  PYTHONIOENCODING=utf-8

RUN echo "**** install radarrsync ****" && \
  mkdir -p /app/radarrsync && \
  curl -fsSL -o /tmp/radarrsync.tar.gz \
    "https://github.com/dairefinn/RadarrSync/archive/${VERSION}.tar.gz" && \
  tar xzf /tmp/radarrsync.tar.gz -C /app/radarrsync --strip-components=1 && \
  sed -i 's/==/>=/' /app/radarrsync/requirements.txt && \
  /app/venv/bin/pip install --no-cache-dir -r /app/radarrsync/requirements.txt && \
  /app/venv/bin/python -c 'import requests' && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

VOLUME /config

WORKDIR /config
