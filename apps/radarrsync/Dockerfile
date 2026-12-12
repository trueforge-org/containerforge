FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

# VERSION is the upstream commit SHA (the fork has no tags). SHA256 is the archive digest.
ARG VERSION
ARG SHA256
USER root

ENV \
  PYTHONUNBUFFERED=1 \
  PYTHONIOENCODING=utf-8

RUN echo "**** install radarrsync ****" && \
  mkdir -p /app/radarrsync && \
  curl -fsSL -o /tmp/radarrsync.tar.gz \
    "https://github.com/dairefinn/RadarrSync/archive/${VERSION}.tar.gz" && \
  echo "${SHA256}  /tmp/radarrsync.tar.gz" | sha256sum -c - && \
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
