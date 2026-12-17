# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9 AS build

ARG VERSION
ARG TARGETARCH
USER root

# Prebuilt tarball is amd64 only (no arm64 build upstream)
RUN test "${TARGETARCH}" = "amd64" || { echo "meshroom: amd64 only"; exit 1; }

RUN \
  echo "**** download meshroom ${VERSION} ****" && \
  curl -fL -o /tmp/meshroom.tar.gz \
    "https://zenodo.org/records/16887472/files/Meshroom-${VERSION}-Linux.tar.gz" && \
  mkdir -p /app/meshroom && \
  tar xzf /tmp/meshroom.tar.gz -C /app/meshroom --strip-components=1 && \
  rm -f /tmp/meshroom.tar.gz

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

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
    libxi6 \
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
