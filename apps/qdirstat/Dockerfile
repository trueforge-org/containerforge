
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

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
