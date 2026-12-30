
# stay on python 3.14, matching apps/changedetection (upstream targets 3.14)
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
ARG MEDIAMTX_VERSION
ARG TARGETARCH
USER root

ENV PYTHONUNBUFFERED=1 \
    PIP_CACHE_DIR=/tmp/pip \
    npm_config_cache=/tmp/npm

RUN \
  echo "**** install runtime and build packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    ffmpeg \
    libffi-dev \
    libssl-dev \
    libvulkan1 \
    mesa-vulkan-drivers \
    nginx-extras && \
  echo "**** fetch fireshare ${VERSION} ****" && \
  mkdir -p /tmp/src && \
  curl -fL "https://github.com/fireshare-app/fireshare/archive/refs/tags/v${VERSION}.tar.gz" -o /tmp/fireshare.tar.gz && \
  tar xzf /tmp/fireshare.tar.gz -C /tmp/src --strip-components=1 && \
  echo "**** build client ****" && \
  cd /tmp/src/app/client && \
  npm ci --silent && \
  npm run build && \
  mkdir -p /app && \
  cp -r build /app/build && \
  cp package.json /app/package.json && \
  cd /tmp && \
  echo "**** install server ****" && \
  sed -i 's#/var/log/nginx/quick-share.log#/tmp/nginx/quick-share.log#' /tmp/src/app/server/fireshare/__init__.py && \
  ! grep -rn '/var/log/' /tmp/src/app/server/fireshare && \
  cp -r /tmp/src/app/server /app/server && \
  cp -r /tmp/src/migrations /app/migrations && \
  /app/venv/bin/pip install -U --no-cache-dir pip setuptools wheel && \
  /app/venv/bin/pip install --no-cache-dir /app/server && \
  echo "**** install mediamtx ${MEDIAMTX_VERSION} for live streaming ****" && \
  curl -fL "https://github.com/bluenviron/mediamtx/releases/download/v${MEDIAMTX_VERSION}/mediamtx_v${MEDIAMTX_VERSION}_linux_${TARGETARCH}.tar.gz" -o /tmp/mediamtx.tar.gz && \
  tar xzf /tmp/mediamtx.tar.gz -C /usr/local/bin mediamtx && \
  mkdir -p /defaults && \
  cp /tmp/src/app/mediamtx/mediamtx.yml /defaults/mediamtx.yml && \
  echo "**** adapt the upstream nginx config to a rootless image ****" && \
  cp /tmp/src/app/nginx/error.html /tmp/src/app/nginx/api_unavailable.html /etc/nginx/ && \
  sed -E \
    -e '/^user +appuser;/d' \
    -e 's#^error_log .*#error_log stderr warn;#' \
    -e 's#^pid .*#pid /tmp/nginx.pid;#' \
    -e 's#/var/cache/nginx/auth#/tmp/nginx/auth#' \
    -e 's#/var/log/nginx/quick-share.log#/tmp/nginx/quick-share.log#' \
    -e 's#((root|alias) +|-f )/(processed|data)/#\1/config/\3/#' \
    -e 's#^http \{#http {\n    client_body_temp_path /tmp/nginx/client_body;\n    proxy_temp_path /tmp/nginx/proxy;\n    fastcgi_temp_path /tmp/nginx/fastcgi;\n    uwsgi_temp_path /tmp/nginx/uwsgi;\n    scgi_temp_path /tmp/nginx/scgi;#' \
    /tmp/src/app/nginx/prod.conf > /defaults/nginx.conf.template && \
  ! grep -nE '(root|alias|-f) +/(processed|data)/|/var/|appuser;' /defaults/nginx.conf.template && \
  echo "**** install licenses ****" && \
  mkdir -p /usr/share/licenses/fireshare && \
  cp /tmp/src/LICENSE /usr/share/licenses/fireshare/ && \
  echo "**** cleanup ****" && \
  apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false \
    build-essential \
    libffi-dev \
    libssl-dev && \
  apt-get clean && \
  rm -rf \
    /root/.npm \
    /tmp/* \
    /var/lib/apt/lists/*

ENV HOME=/config \
    TMPDIR=/tmp \
    FLASK_APP=/app/server/fireshare:create_app() \
    ENVIRONMENT=production \
    DATA_DIRECTORY=/config/data \
    PROCESSED_DIRECTORY=/config/processed \
    VIDEO_DIRECTORY=/config/videos \
    IMAGE_DIRECTORY=/config/images \
    TEMPLATE_PATH=/app/server/fireshare/templates \
    TRANSCODE_GPU=false \
    FIRESHARE_LITE=true \
    FIRESHARE_PORT=8080

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
# RTMP input for live streaming
EXPOSE 1935
VOLUME /config
