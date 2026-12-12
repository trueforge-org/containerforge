FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

ARG VERSION
ARG TVHPROXY_COMMIT=08096e664aca5b59059de7f609bd9e0aaba95191
USER root

ENV \
  PYTHONUNBUFFERED=1 \
  PYTHONDONTWRITEBYTECODE=1 \
  HOME=/tmp

# Upstream is archived and publishes no releases, so the files are fetched from one pinned commit.
RUN set -eux; \
  echo "*** Installing tvhProxy ***"; \
  mkdir -p /app/tvhproxy/templates /usr/share/licenses/tvhproxy; \
  curl -fsSL -o /app/tvhproxy/tvhProxy.py \
    "https://raw.githubusercontent.com/jkaberg/tvhProxy/${TVHPROXY_COMMIT}/tvhProxy.py"; \
  curl -fsSL -o /app/tvhproxy/templates/device.xml \
    "https://raw.githubusercontent.com/jkaberg/tvhProxy/${TVHPROXY_COMMIT}/templates/device.xml"; \
  curl -fsSL -o /usr/share/licenses/tvhproxy/LICENSE \
    "https://raw.githubusercontent.com/jkaberg/tvhProxy/${TVHPROXY_COMMIT}/LICENSE"; \
  /app/venv/bin/pip install --no-cache-dir flask requests gevent; \
  chown -R root:root /app/tvhproxy; \
  chmod -R a+rX /app/tvhproxy; \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 5004
VOLUME /config
WORKDIR /app/tvhproxy
