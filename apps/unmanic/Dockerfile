FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
USER root

ENV \
  HOME_DIR=/config \
  PYTHONUNBUFFERED=1 \
  PIP_CACHE_DIR=/tmp/pip-cache

RUN echo "*** Installing runtime tools ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ffmpeg \
    libimage-exiftool-perl \
    sqlite3 && \
  rm -rf /var/lib/apt/lists/*

# The sdist is not downloaded: pip cannot prepare its metadata (setup.py reports version 'UNKNOWN'). The LICENSE comes from the wheel instead.
RUN echo "*** Installing Unmanic ${VERSION} ***" && \
  mkdir -p /tmp/unmanic-dist/wheel /tmp/unmanic-dist/whl && \
  /app/venv/bin/pip download --no-deps --only-binary :all: --dest /tmp/unmanic-dist/wheel "unmanic==${VERSION}" && \
  cd /tmp/unmanic-dist && \
  /app/venv/bin/pip install --no-cache-dir wheel/unmanic-0.4.1-py3-none-any.whl && \
  mkdir -p /usr/share/licenses/unmanic && \
  /app/venv/bin/python -m zipfile -e wheel/unmanic-0.4.1-py3-none-any.whl whl && \
  cp /tmp/unmanic-dist/whl/unmanic-0.4.1.dist-info/licenses/LICENSE /usr/share/licenses/unmanic/LICENSE && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/unmanic-dist /tmp/pip-cache && \
  chown -R root:root /app && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

EXPOSE 8888

VOLUME /config

WORKDIR /config
