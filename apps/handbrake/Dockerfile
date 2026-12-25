FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config \
    XDG_CACHE_HOME=/tmp/.cache \
    XDG_RUNTIME_DIR=/tmp/.XDG

RUN \
  echo "**** install handbrake cli ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    "handbrake-cli=${VERSION}*" && \
  echo "**** ship licence ****" && \
  mkdir -p /usr/share/licenses/handbrake && \
  cp /usr/share/doc/handbrake-cli/copyright /usr/share/licenses/handbrake/copyright && \
  echo "**** cleanup ****" && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/*

# add local files
USER apps
COPY --chmod=0755 . /

# volumes
VOLUME /config
VOLUME /storage
VOLUME /output

WORKDIR /config
