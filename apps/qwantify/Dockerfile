FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4 AS server
ARG VERSION
USER root
ENV GOCACHE=/tmp/go-build GOPATH=/tmp/go CGO_ENABLED=1
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
WORKDIR /src
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      git ca-certificates curl gcc g++ pkg-config cmake make libxcb1-dev \
      libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev \
      libx11-dev libxrandr-dev libxtst-dev libgtk-3-dev && \
    curl -fsSL "https://codeload.github.com/wanjohiryan/Arc3dia/tar.gz/${VERSION}" | \
      tar xz --strip-components=1 --wildcards "*/server/*" && \
    cd /tmp && \
    git clone --depth=1 https://github.com/jtanx/libclipboard && \
    cd libclipboard && \
    cmake . -DCMAKE_POLICY_VERSION_MINIMUM=3.5 && \
    make -j4 && \
    make install && \
    cd /src/server && \
    go build -o /usr/local/bin/qwantify-server ./cmd/neko/ && \
    rm -rf /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4 AS client
ARG VERSION
USER root
ENV npm_config_cache=/tmp/npm
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
WORKDIR /src
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates curl && \
    curl -fsSL "https://codeload.github.com/wanjohiryan/Arc3dia/tar.gz/${VERSION}" | \
      tar xz --strip-components=1 --wildcards "*/client/*" && \
    cd client && \
    npm install --no-fund --no-audit && \
    npm run build && \
    rm -rf /var/lib/apt/lists/* /tmp/npm

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

USER root

ENV HOME=/config

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      xvfb \
      pulseaudio \
      dbus-x11 \
      supervisor \
      libxrandr2 \
      libxtst6 \
      libxcvt0 \
      libgtk-3-0t64 \
      libgstreamer1.0-0 \
      libgstreamer-plugins-base1.0-0 \
      gstreamer1.0-plugins-base \
      gstreamer1.0-plugins-good \
      gstreamer1.0-pulseaudio \
      fonts-noto-color-emoji && \
    rm -rf /var/lib/apt/lists/*

COPY --from=server /usr/local/bin/qwantify-server /usr/local/bin/qwantify-server
COPY --from=client /src/client/dist /var/www/qwantify

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
