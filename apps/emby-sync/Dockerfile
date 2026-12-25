FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
USER root

ENV \
  HOME=/tmp \
  FLASK_APP=emby-sync.py \
  DATABASE_URL=sqlite:////config/app.db

RUN echo "*** Installing emby-sync ***" && \
  mkdir -p /app/emby-sync && \
  curl -o \
    /tmp/emby-sync.tar.gz -L \
    "https://github.com/cameronurnes/emby-sync/archive/${VERSION}.tar.gz" && \
  tar xzf \
    /tmp/emby-sync.tar.gz -C \
    /app/emby-sync --strip-components=1 && \
  sed -i \
    -e 's/^from werkzeug.urls import url_parse$/from urllib.parse import urlparse as url_parse/' \
    /app/emby-sync/app/routes.py && \
  sed -i \
    -e 's/^def sync_cycle():$/def sync_cycle():\n    with app.app_context():\n        _sync_cycle()\n\ndef _sync_cycle():/' \
    /app/emby-sync/app/functions.py && \
  /app/venv/bin/pip install --no-cache-dir \
    "Flask>=3,<4" "Flask-SQLAlchemy>=3.1,<4" "SQLAlchemy>=2,<3" \
    "Flask-Migrate>=4,<5" "Flask-Login>=0.6.3" "Flask-WTF>=1.2,<2" \
    "WTForms>=3,<4" "Flask-APScheduler>=1.13,<2" "Flask-Bootstrap==3.3.7.1" \
    "requests>=2.32" gunicorn && \
  echo "*** Cleaning Up ***" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

WORKDIR /app/emby-sync

EXPOSE 5000

VOLUME /config
