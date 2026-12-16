FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

# set version label
ARG VERSION
ARG VENDOR
USER root

ENV \
    PTS_IN_DOCKER=1 \
    PTS_CONFIG_DIR=/config \
    PTS_LOG_DIR=/config \
    PTS_CACHE_DIR=/tmp/plextraktsync \
    PYTHONUNBUFFERED=1 \
    HOME=/config

# Pure-Python wheel from PyPI, installed into the base /app/venv at build time only.
# UNVERIFIED: the wheel digest should be checked against the PyPI JSON before merge.
RUN \
  echo "**** install plextraktsync ****" && \
  PIP_CACHE_DIR=/tmp/pip-cache /app/venv/bin/pip install --no-cache-dir "plextraktsync==${VERSION}" && \
  /app/venv/bin/pip show plextraktsync | grep -x "Version: ${VERSION}" > /dev/null && \
  echo "**** licence ****" && \
  lic="$(find /app/venv/lib -path '*plextraktsync-*.dist-info/*' -type f -iname 'LICENSE*' | head -n 1)" && \
  test -n "${lic}" && \
  install -D -m 0644 "${lic}" /usr/share/licenses/plextraktsync/LICENSE && \
  echo "**** permissions and config dir ****" && \
  chown -R root:root /app && \
  chmod -R 755 /app && \
  install -d -o apps -g apps /config && \
  echo "**** cleanup ****" && \
  rm -rf \
    /root/.cache \
    /tmp/*

# copy local files
USER apps
COPY --chmod=0755 . /

# no ports: the sync only makes outbound calls to Plex and Trakt
VOLUME /config

WORKDIR /config

ENTRYPOINT ["/start.sh"]
