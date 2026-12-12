# The OpenWebRX+ PPA python3-csdr package is built for Python 3.12 only (python3 << 3.13), so the
# DSP stack (csdr, pycsdr, owrx_connector) and OpenWebRX+ itself are built from source against the
# Python 3.14 of the ubuntu base.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS build

ARG VERSION
# luarvique/openwebrx has no release tags for the app version: pin the commit that sets owrx/version.py to VERSION.
ARG OPENWEBRX_COMMIT=e831e01cd5621a3f7c4a8bb1b344c048dc78c827
ARG OPENWEBRX_SHA256=a3a6b52f71d44d45b549cc6bdf9b39a9ea7242a04e2e0d413d088582df5c8d01
ARG CSDR_VERSION=0.18.45
ARG CSDR_SHA256=e74bb3663aaaed429265109ec8502c367cdc05fbde2493ed158ced1b084213fd
ARG PYCSDR_VERSION=0.18.45
ARG PYCSDR_SHA256=703e27a286172063535b75de6c4220258e05a2d452c41c47c7a884d132c9422e
ARG OWRX_CONNECTOR_VERSION=0.6.5
# renovate: datasource=pypi depName=pycryptodomex
ARG PYCRYPTODOMEX_VERSION=3.24.2
ARG OWRX_CONNECTOR_SHA256=63a7bccf5beab0220136829850b46df56c79ddb4b6d77d9ea191d1fd527ed7ec

USER root

# hadolint ignore=DL3008
RUN \
  echo "**** install build dependencies ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    cmake \
    curl \
    libfftw3-dev \
    librtlsdr-dev \
    libsamplerate0-dev \
    libsoapysdr-dev \
    pkg-config \
    python3-dev \
    python3-pip \
    python3-setuptools \
    python3-wheel && \
  rm -rf /var/lib/apt/lists/*

# hadolint ignore=DL3003
RUN \
  set -eux && \
  fetch() { \
    curl -fsSL -o "/tmp/$1.tar.gz" "$2" && \
    echo "$3  /tmp/$1.tar.gz" | sha256sum -c - && \
    mkdir -p "/tmp/src/$1" && \
    tar -xzf "/tmp/$1.tar.gz" -C "/tmp/src/$1" --strip-components 1; \
  } && \
  fetch csdr "https://github.com/luarvique/csdr/archive/refs/tags/${CSDR_VERSION}.tar.gz" "${CSDR_SHA256}" && \
  fetch pycsdr "https://github.com/luarvique/pycsdr/archive/refs/tags/${PYCSDR_VERSION}.tar.gz" "${PYCSDR_SHA256}" && \
  fetch owrx_connector "https://github.com/luarvique/owrx_connector/archive/refs/tags/${OWRX_CONNECTOR_VERSION}.tar.gz" "${OWRX_CONNECTOR_SHA256}" && \
  fetch openwebrx "https://github.com/luarvique/openwebrx/archive/${OPENWEBRX_COMMIT}.tar.gz" "${OPENWEBRX_SHA256}" && \
  grep -q "\"${VERSION}\"" /tmp/src/openwebrx/owrx/version.py && \
  echo "**** csdr ****" && \
  cmake -S /tmp/src/csdr -B /tmp/build/csdr -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local && \
  cmake --build /tmp/build/csdr -j"$(nproc)" && \
  cmake --install /tmp/build/csdr && \
  ldconfig && \
  echo "**** pycsdr ****" && \
  pip install --no-cache-dir --no-deps --no-build-isolation --break-system-packages /tmp/src/pycsdr && \
  echo "**** owrx_connector ****" && \
  cmake -S /tmp/src/owrx_connector -B /tmp/build/owrx_connector -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local && \
  cmake --build /tmp/build/owrx_connector -j"$(nproc)" && \
  cmake --install /tmp/build/owrx_connector && \
  echo "**** pycryptodomex (Ubuntu only ships the Crypto namespace, OpenWebRX+ imports Cryptodome) ****" && \
  pip install --no-cache-dir --break-system-packages "pycryptodomex==${PYCRYPTODOMEX_VERSION}" && \
  echo "**** openwebrx ****" && \
  pip install --no-cache-dir --no-deps --no-build-isolation --break-system-packages /tmp/src/openwebrx && \
  mkdir -p /usr/local/share/openwebrx.dist && \
  cd /tmp/src/openwebrx && \
  cp -a bands.json bands-r1.json bands-r2.json bands-r3.json bookmarks.d openwebrx.conf /usr/local/share/openwebrx.dist/

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
USER root

ENV TMPDIR=/tmp \
    XDG_CACHE_HOME=/tmp/.cache \
    HOME=/tmp \
    PYTHONDONTWRITEBYTECODE=1

# Runtime libraries for csdr, owrx_connector and the SDR front ends (rtl-sdr, SoapySDR), plus sox and the
# Python modules OpenWebRX+ imports (setuptools provides distutils on Python 3.12+).
# hadolint ignore=DL3008
RUN \
  echo "**** install runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libfftw3-single3 \
    libsamplerate0 \
    libsoapysdr0.8 \
    libusb-1.0-0 \
    python3 \
    python3-paho-mqtt \
    python3-setuptools \
    rtl-sdr \
    sox && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

COPY --from=build /usr/local /usr/local

RUN \
  echo "**** link libraries ****" && \
  ldconfig && \
  echo "**** pristine config for first-run seeding ****" && \
  mkdir -p /etc/openwebrx.dist /config && \
  cp -a /usr/local/share/openwebrx.dist/. /etc/openwebrx.dist/ && \
  ln -s /config/etc /etc/openwebrx && \
  echo "**** plugins live on /config ****" && \
  htdocs="$(python3 -c 'import htdocs; print(list(htdocs.__path__)[0])')" && \
  rm -rf "${htdocs}/plugins" && \
  ln -s /config/plugins "${htdocs}/plugins" && \
  echo "**** cleanup ****" && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8073
VOLUME /config

WORKDIR /config
