FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH

USER root

# Desktop stack: Xvfb (virtual X display), openbox (window manager), x11vnc (VNC server
# on localhost only), websockify + novnc (browser client served on port 3000).
RUN \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    novnc \
    openbox \
    websockify \
    x11-xserver-utils \
    x11vnc \
    xfonts-base \
    xvfb && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

ENV HOME=/config \
    TITLE="Ubuntu Openbox"

USER apps
COPY --chmod=0755 . /

WORKDIR /config
EXPOSE 3000
VOLUME /config
