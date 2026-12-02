
# Red-DiscordBot 3.5.24 requires Python <3.12 (PyPI requires_python), and the python base is 3.15.2, so this image
# uses the ubuntu base and builds CPython 3.11.15 from source into /usr/local. The tarball is pinned by sha256 below;
# that hash matches the python.org release, whose detached GPG signature was checked against the Python release key.
# UNVERIFIED: ship the GPL-3.0 LICENSE file (not fetched in context).

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_ROOT_USER_ACTION=ignore \
    SODIUM_INSTALL=system \
    HOME=/config

# build packages for CPython 3.11 and native wheels (apsw, PyNaCl, cffi); build-essential is removed again after the install
RUN \
  echo "**** install build packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    libbz2-dev \
    libffi-dev \
    libgdbm-dev \
    liblzma-dev \
    libncurses-dev \
    libreadline-dev \
    libsodium-dev \
    libsqlite3-dev \
    libssl-dev \
    uuid-dev \
    zlib1g-dev && \
  echo "**** build cpython 3.11.15 into /usr/local ****" && \
  curl -fsSL -o /tmp/Python-3.11.15.tgz https://www.python.org/ftp/python/3.11.15/Python-3.11.15.tgz && \
  echo "f4de1b10bd6c70cbb9fa1cd71fc5038b832747a74ee59d599c69ce4846defb50  /tmp/Python-3.11.15.tgz" > /tmp/python.sha256 && \
  sha256sum -c /tmp/python.sha256 && \
  tar -xzf /tmp/Python-3.11.15.tgz -C /tmp && \
  (cd /tmp/Python-3.11.15 && ./configure --prefix=/usr/local && make -j"$(nproc)" && make altinstall) && \
  echo "**** install red into a prebuilt venv ****" && \
  python3.11 -m venv /app/venv && \
  /app/venv/bin/pip install "Red-DiscordBot==${VERSION}" && \
  echo "**** cleanup ****" && \
  apt-get purge -y --auto-remove build-essential && \
  apt-get clean && \
  rm -rf /tmp/* /var/lib/apt/lists/* && \
  chown -R root:root /app && \
  chmod -R 755 /app

# add local files (start.sh)
USER apps
COPY --chmod=0755 . /

# data (config, cogs, venv) lives in /config
VOLUME /config
WORKDIR /config
