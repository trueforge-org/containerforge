FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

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
