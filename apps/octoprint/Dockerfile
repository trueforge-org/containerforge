FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION
ARG TARGETARCH
USER root

ENV PYTHONUNBUFFERED=1 \
  PIP_CACHE_DIR=/tmp/pip \
  XDG_CACHE_HOME=/tmp/.cache \
  PIP_USER=false

RUN \
  echo "**** install build and runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    libffi-dev \
    libjpeg-dev \
    zlib1g-dev \
    libyaml-dev \
    avrdude \
    ffmpeg \
    imagemagick \
    libjpeg-turbo8 \
    openssh-client && \
  echo "**** install octoprint ${VERSION} ****" && \
  mkdir -p /tmp/ds && \
  python3 -m pip download -d /tmp/ds \
    --no-deps --only-binary=:all: --no-cache-dir \
    "OctoPrint==${VERSION}" && \
  python3 -m pip install --no-cache-dir \
    "/tmp/ds/octoprint-${VERSION}-py3-none-any.whl" && \
  echo "**** install licence ****" && \
  mkdir -p /usr/share/licenses/octoprint && \
  (cp /usr/local/lib/python3*/site-packages/octoprint-${VERSION}.dist-info/licenses/* \
    /usr/share/licenses/octoprint/ 2>/dev/null || \
   curl -fsSL -o /usr/share/licenses/octoprint/LICENSE.txt \
    "https://raw.githubusercontent.com/OctoPrint/OctoPrint/${VERSION}/LICENSE.txt") && \
  echo "**** cleanup ****" && \
  apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false \
    build-essential libffi-dev libjpeg-dev zlib1g-dev libyaml-dev && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    /root/.cache \
    /var/lib/apt/lists/*

# Plugin installs from the OctoPrint UI go to the persistent user site at /config/plugins.
# OctoPrint must run from the system Python, because the base image's /app/venv disables user site-packages.
ENV HOME=/config \
  PIP_USER=true \
  PYTHONUSERBASE=/config/plugins \
  PATH=/config/plugins/bin:$PATH

USER apps
COPY --chmod=0755 . /

EXPOSE 5000

VOLUME /config

WORKDIR /config
