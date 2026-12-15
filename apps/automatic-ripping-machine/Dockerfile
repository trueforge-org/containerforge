
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# UNVERIFIED: apt package names on this base, and the python 3.15 compatibility of ARM's requirements.txt.
# Fallback if either fails: ghcr.io/trueforge-org/ubuntu:26.04 with apt python3.
# MakeMKV is NOT bundled in this draft (plan sections 3 and 10): no build stage yet.
RUN \
  echo "**** install runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    handbrake-cli \
    ffmpeg \
    abcde \
    lsdvd \
    eject \
    cd-discid \
    cdparanoia \
    flac \
    imagemagick \
    git \
    libcurl4-openssl-dev \
    libudev-dev && \
  echo "**** fetch automatic-ripping-machine ****" && \
  mkdir -p /app/arm && \
  curl -fsSL -o \
    /tmp/arm.tar.gz \
    "https://github.com/automatic-ripping-machine/automatic-ripping-machine/archive/refs/tags/${VERSION}.tar.gz" && \
  # UNVERIFIED: no checksum is published upstream.
  tar xzf \
    /tmp/arm.tar.gz -C \
    /app/arm --strip-components=1 && \
  # arm-dependencies is a git submodule (not in the tag tarball); requirements.txt includes it.
  # Pinned to the commit recorded for tag 2.25.0 in ARM's .gitmodules; update together with VERSION.
  curl -fsSL -o \
    /tmp/arm-dependencies.tar.gz \
    "https://github.com/automatic-ripping-machine/arm-dependencies/archive/6434891c8cbc8c351a4b7b4198043a67246a4672.tar.gz" && \
  mkdir -p /app/arm/arm-dependencies && \
  tar xzf \
    /tmp/arm-dependencies.tar.gz -C \
    /app/arm/arm-dependencies --strip-components=1 && \
  # ARM pins greenlet==3.1.1, which does not compile on Python 3.15 (base image); 3.5.6 ships cp315 wheels.
  sed -i 's/^greenlet==3\.1\.1$/greenlet==3.5.6/' /app/arm/arm-dependencies/requirements.txt && \
  grep -qx 'greenlet==3.5.6' /app/arm/arm-dependencies/requirements.txt && \
  # ARM pins SQLAlchemy 2.0.19, which fails to import on Python 3.15 (base image); 2.0.58 supports it.
  sed -i 's/^SQLAlchemy==2\.0\.19$/SQLAlchemy==2.0.58/' /app/arm/arm-dependencies/requirements.txt && \
  grep -qx 'SQLAlchemy==2.0.58' /app/arm/arm-dependencies/requirements.txt && \
  echo "**** python venv (read-only at runtime) ****" && \
  python3 -m venv /app/venv-arm && \
  PIP_CACHE_DIR=/tmp/pip /app/venv-arm/bin/pip install --no-cache-dir -r /app/arm/requirements.txt && \
  echo "**** seed config files for /config (UNVERIFIED paths in upstream setup/) ****" && \
  mkdir -p /defaults && \
  cp /app/arm/setup/arm.yaml /app/arm/setup/apprise.yaml /defaults/ && \
  cp /app/arm/setup/.abcde.conf /defaults/abcde.conf && \
  echo "**** license ****" && \
  mkdir -p /usr/share/licenses/automatic-ripping-machine && \
  cp /app/arm/LICENSE /usr/share/licenses/automatic-ripping-machine/LICENSE && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/*

# copy local files (start.sh, defaults/ and other allow-listed paths)
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 8080
VOLUME /config

WORKDIR /config
