FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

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
    handbrake-cli && \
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
