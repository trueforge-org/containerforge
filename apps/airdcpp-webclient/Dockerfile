FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS buildstage

ARG VERSION
ARG TARGETARCH
USER root

# amd64: upstream portable tarball, pinned by sha256 (computed from the download, no published checksum).
# Update the checksum on every version bump.
# arm64: no vendor tarball, so the daemon is compiled with CMake.
RUN echo "*** Installing airdcpp-webclient ***" && \
  mkdir -p /app && \
  if [ "$TARGETARCH" = "amd64" ]; then \
    curl -fL -o \
      /tmp/airdcpp.tar.gz \
      "https://web-builds.airdcpp.net/stable/airdcpp_${VERSION}_webui-${VERSION}_64-bit_portable.tar.gz" && \
    echo "fe89c40d1bbb11350e5e175f60ca9de325dbc6e5a778024429ba1bdf633bad1a  /tmp/airdcpp.tar.gz" | sha256sum -c - && \
    tar xzf \
      /tmp/airdcpp.tar.gz -C \
      /app/ && \
    rm /tmp/airdcpp.tar.gz; \
  else \
    apt-get update && \
    apt-get install -y --no-install-recommends \
      build-essential cmake git nodejs npm \
      libboost-all-dev libssl-dev libcurl4-openssl-dev libsqlite3-dev \
      libbz2-dev zlib1g-dev libicu-dev libminiupnpc-dev libnatpmp-dev \
      libmaxminddb-dev libtbb-dev libleveldb-dev \
      libwebsocketpp-dev nlohmann-json3-dev && \
    git clone --depth 1 --branch "${VERSION}" --recurse-submodules \
      https://github.com/airdcpp-web/airdcpp-webclient /tmp/airdcpp-src && \
    mkdir -p /tmp/airdcpp-src/build && \
    cd /tmp/airdcpp-src/build && \
    cmake -DCMAKE_BUILD_TYPE=Release -DINSTALL_WEB_UI=ON \
      -DCMAKE_INSTALL_PREFIX=/app/airdcpp-webclient .. && \
    make -j"$(nproc)" && \
    make install && \
    ln -s bin/airdcppd /app/airdcpp-webclient/airdcppd && \
    ln -s share/airdcpp/web-resources /app/airdcpp-webclient/web-resources && \
    rm -rf /tmp/airdcpp-src; \
  fi && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/* /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/python:3.15.2

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config

COPY --from=buildstage /app /app

# arm64 daemon is dynamically linked against the Ubuntu Boost/UPnP/NAT-PMP/MaxMind/TBB/LevelDB
# runtime libraries. amd64 ships a self-contained portable tarball, so only arm64 installs them.
RUN if [ "$TARGETARCH" = "arm64" ]; then \
    apt-get update && \
    apt-get install -y --no-install-recommends \
      libboost-regex1.90.0 libboost-thread1.90.0 libleveldb1d libmaxminddb0 \
      libminiupnpc21 libnatpmp1t64 libtbb12 && \
    rm -rf /var/lib/apt/lists/*; \
  fi

# No license file ships with the tarball or repo. The license comes from the GPL headers in the source.
RUN mkdir -p /usr/share/licenses/airdcpp-webclient && \
  printf '%s\n' \
    "AirDC++ Web Client is licensed under GPL-2.0-or-later (see the source file headers)." \
    "Source: https://github.com/airdcpp-web/airdcpp-webclient" \
    > /usr/share/licenses/airdcpp-webclient/NOTICE && \
  chown -R apps:apps /app && \
  chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

EXPOSE 5600 5601 21248 21249

VOLUME /config
