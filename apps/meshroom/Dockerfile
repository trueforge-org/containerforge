# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS build

ARG VERSION
ARG TARGETARCH
USER root

# Prebuilt tarball is amd64 only (no arm64 build upstream)
RUN test "${TARGETARCH}" = "amd64" || { echo "meshroom: amd64 only"; exit 1; }

RUN \
  echo "**** download meshroom ${VERSION} ****" && \
  curl -fL -o /tmp/meshroom.tar.gz \
    "https://github.com/alicevision/Meshroom/releases/download/v${VERSION}/Meshroom-${VERSION}-linux-full.tar.gz" && \
  mkdir -p /app/meshroom && \
  tar xzf /tmp/meshroom.tar.gz -C /app/meshroom --strip-components=1 && \
  rm -f /tmp/meshroom.tar.gz

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH
USER root

# UNVERIFIED: the package list is a starting point; add only what ldd reports missing for the bundle
RUN \
  echo "**** install runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libgl1 \
    libglu1-mesa \
    libice6 \
    libsm6 \
    libxcb-cursor0 \
    libxcb-icccm4 \
    libxcb-image0 \
    libxcb-keysyms1 \
    libxcb-render-util0 \
    libxcb-render0 \
    libxcb-shape0 \
    libxcb-util1 \
    libxcb-xkb1 \
    libxi6 \
    libxkbcommon-x11-0 \
    libxkbcommon0 \
    libxrender1 \
    libegl1 \
    libgles2 \
    openssh-server \
    xauth && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

COPY --from=build /app/meshroom /app/meshroom

ENV HOME=/config \
    XDG_CACHE_HOME=/tmp/cache \
    XDG_CONFIG_HOME=/config/.config

WORKDIR /app/meshroom

EXPOSE 2222
VOLUME /config

COPY --chmod=0755 . /

USER apps
