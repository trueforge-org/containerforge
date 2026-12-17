FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

# set version label
ARG VERSION
USER root

RUN \
  echo "**** install runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    dotnet-runtime-10.0=10.0.15-0ubuntu1~26.04.1 && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/* \
    $HOME/.cache && \
  rm -rf /var/lib/apt/lists/*

# The server is downloaded into /config at first start (read-only /app rule), so nothing is fetched here.

# copy local files
USER apps
COPY --chmod=0755 . /

ENV VS_CHANNEL=stable \
    STATIC_V=""

# ports and volumes
EXPOSE 42420
VOLUME /config

WORKDIR /config
