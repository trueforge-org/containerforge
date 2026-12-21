FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

# set version label
ARG VERSION
USER root

# environment settings
ENV PYTHONUNBUFFERED=1 \
    PYTHONIOENCODING=utf-8

RUN echo "**** install radicale ****" && \
  python3 -m venv /app/venv && \
  /app/venv/bin/pip install --no-cache-dir \
    "radicale[bcrypt]==${VERSION}" && \
  echo "**** install license ****" && \
  mkdir -p /usr/share/licenses/radicale && \
  curl -fsSL "https://raw.githubusercontent.com/Kozea/Radicale/v${VERSION}/COPYING.md" \
    -o /usr/share/licenses/radicale/COPYING.md && \
  echo "**** cleanup ****" && \
  chown -R apps:apps /app && \
  chmod -R 755 /app && \
  rm -rf \
    /tmp/* \
    $HOME/.cache

ENV HOME=/config \
    RADICALE_CONFIG=/config/config

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 5232
VOLUME /config

WORKDIR /config
