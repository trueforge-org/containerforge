FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION

ENV HOME=/config

USER root
WORKDIR /app

RUN set -eux; \
  curl -fsSL -o /tmp/pps.tar.gz "https://github.com/rnagabhyrava/plex-playlist-sync/archive/refs/tags/v${VERSION}.tar.gz"; \
  mkdir -p /app/plex-playlist-sync; \
  tar xzf /tmp/pps.tar.gz -C /app/plex-playlist-sync --strip-components=1; \
  pip install --no-cache-dir -r /app/plex-playlist-sync/requirements.txt; \
  rm -rf /data; ln -s /config/data /data; \
  mkdir -p /usr/share/licenses/plex-playlist-sync; \
  cp /app/plex-playlist-sync/LICENSE.md /usr/share/licenses/plex-playlist-sync/LICENSE.md; \
  chown -R root:root /app/plex-playlist-sync; chmod -R a+rX,go-w /app/plex-playlist-sync; \
  rm -rf /tmp/* /root/.cache

USER apps
COPY --chmod=0755 . /

WORKDIR /config
VOLUME /config
