FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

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
