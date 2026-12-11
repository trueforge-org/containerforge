# UNVERIFIED (draft): upstream builds on ghcr.io/m1k1o/neko/base, which was not read.
# This draft uses the ContainerForge ubuntu base. The desktop stack is not confirmed to work,
# and the base decision (plan section 3) is still open. Browser sidecars are separate apps.

# Upstream publishes no release assets, so the client and the server are built from the tagged source.
# The trueforge ubuntu base ships node and go, so node:/golang: build images are not needed.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS client
ARG VERSION
USER root
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
WORKDIR /src
RUN apt-get update && \
  apt-get install -y --no-install-recommends ca-certificates curl && \
  curl -fsSL "https://github.com/m1k1o/neko/archive/refs/tags/${VERSION}.tar.gz" | \
    tar xz --strip-components=2 --wildcards "*/client" && \
  npm_config_cache=/tmp/npm npm ci && \
  npm_config_cache=/tmp/npm npm run build && \
  rm -rf /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS server
ARG VERSION
USER root
ENV GOCACHE=/tmp/go-build GOPATH=/tmp/go
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
WORKDIR /src
RUN apt-get update && \
  apt-get install -y --no-install-recommends \
    ca-certificates curl \
    libx11-dev libxrandr-dev libxtst-dev libgtk-3-dev libxcvt-dev \
    libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev && \
  curl -fsSL "https://github.com/m1k1o/neko/archive/refs/tags/${VERSION}.tar.gz" | \
    tar xz --strip-components=2 --wildcards "*/server" && \
  GIT_TAG="${VERSION}" ./build core && \
  rm -rf /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

USER root

ENV HOME=/config

# UNVERIFIED: package names on ubuntu 26.04 (xorg, openbox, pulseaudio, supervisor) are not checked.
RUN apt-get update && \
  apt-get install -y --no-install-recommends \
    xvfb \
    openbox \
    pulseaudio \
    supervisor \
    ca-certificates \
    curl \
    libxrandr2 \
    libxtst6 \
    libxcvt0 \
    libgtk-3-0t64 \
    libgstreamer1.0-0 \
    libgstreamer-plugins-base1.0-0 \
    gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-good \
    gstreamer1.0-pulseaudio && \
  rm -rf /var/lib/apt/lists/*

COPY --from=server --chmod=0755 /src/bin/neko /usr/bin/neko
COPY --from=client /src/dist/ /var/www

# UNVERIFIED: Xorg, the neko server and the browsers need rework to run as apps (plan section 9).
USER apps
COPY --chmod=0755 . /

EXPOSE 8080
# WebRTC media range (plan section 9: needs host networking or explicit port mapping at runtime).
EXPOSE 52000-52100/udp

VOLUME /config
