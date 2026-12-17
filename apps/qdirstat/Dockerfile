
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# environment settings
ENV HOME=/config

RUN \
  echo "**** install packages ****" && \
  apt-get update && apt-get install -y --no-install-recommends \
    novnc \
    qdirstat \
    websockify \
    x11vnc \
    xvfb && \
  echo "**** cleanup ****" && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/*

USER apps
COPY --chmod=0755 . /


EXPOSE 5800 5900

VOLUME /config

WORKDIR /config
