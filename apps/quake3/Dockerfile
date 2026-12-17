FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

ARG VERSION
USER root

# ioquake3 apt package version on ubuntu 26.04 (amd64 and arm64): ${PACKAGE_VERSION}.
# Game pak files are NOT installed here; they are supplied by the user into /config.
ARG PACKAGE_VERSION
RUN apt-get update && \
    apt-get install -y --no-install-recommends "ioquake3=${PACKAGE_VERSION}" && \
    mkdir -p /usr/share/licenses/quake3 /config && \
    cp /usr/share/doc/ioquake3/copyright /usr/share/licenses/quake3/copyright && \
    chown apps:apps /config && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

ENV HOME=/config \
    Q3_PORT=27960 \
    Q3_MAP=q3dm0

USER apps
COPY --chmod=0755 . /

# The chart declares the game port as udp, and the upstream image has no EXPOSE.
EXPOSE 27960/udp

VOLUME /config
